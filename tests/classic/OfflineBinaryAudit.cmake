# VKey - audit a built offline VKeyClassic.exe (VKEY_OFFLINE_CLASSIC=ON).
# SPDX-License-Identifier: GPL-3.0-only
#
# Checks the artifacts, not the sources:
# 1. The generated trust pins name only the VKeyTSF.dll of this same build.
# 2. Neither the executable nor VKeyTSF.dll imports a network DLL, a
#    download/Authenticode API or the dynamic MSVC runtime.
# 3. Neither carries an updater, Report-bug or release-download URL, the
#    upstream signer name or the upstream update-signing key.
#
# Usage: cmake -DEXE=<VKeyClassic.exe> -DTSF=<VKeyTSF.dll>
#              -DHASH_HEADER=<ExtensionHashes.generated.h>
#              -DSIGNING_KEY_HEADER=<src/core/security/UpdateSigningKey.h>
#              -P OfflineBinaryAudit.cmake

foreach(input IN ITEMS EXE TSF HASH_HEADER SIGNING_KEY_HEADER)
    if(NOT DEFINED ${input} OR NOT EXISTS "${${input}}")
        message(FATAL_ERROR "${input} is missing: '${${input}}'")
    endif()
endforeach()

set(failures "")

# ── 1. Trust pins ──────────────────────────────────────────────────────────
file(READ "${HASH_HEADER}" pins)
file(SHA256 "${TSF}" tsf_hash)
foreach(pin IN ITEMS kWatchdogSha256 kBrowserHostSha256 kTsfSha256
                     kReleaseWatchdogSha256 kReleaseBrowserHostSha256)
    if(NOT pins MATCHES "${pin}\\[\\] = \"([0-9a-f]*)\"")
        list(APPEND failures "pin ${pin} not found in ${HASH_HEADER}")
        continue()
    endif()
    set(value "${CMAKE_MATCH_1}")
    if(pin STREQUAL "kTsfSha256")
        if(NOT value STREQUAL tsf_hash)
            list(APPEND failures
                "kTsfSha256 '${value}' is not this build's VKeyTSF.dll '${tsf_hash}'")
        endif()
    elseif(NOT value STREQUAL "")
        list(APPEND failures "${pin} must be empty in an offline build, got '${value}'")
    endif()
endforeach()

# ── 2/3. Binary bytes (EXE and TSF) ────────────────────────────────────────

function(_vkey_utf16le_hex text out)
    string(HEX "${text}" ascii_hex)
    string(REGEX REPLACE "(..)" "\\100" wide_hex "${ascii_hex}")
    set(${out} "${wide_hex}" PARENT_SCOPE)
endfunction()

# Import table names are ASCII. Linkers keep the DLL-name casing of the import
# library, so both common spellings are listed.
set(forbidden_ascii
    urlmon.dll URLMON.dll
    winhttp.dll WINHTTP.dll
    wininet.dll WININET.dll
    ws2_32.dll WS2_32.dll
    URLDownloadToFileW URLDownloadToFileA URLOpenBlockingStreamW
    WinHttpOpen InternetOpenW InternetOpenA
    WinVerifyTrust
)
file(READ "${SIGNING_KEY_HEADER}" key_header)
if(NOT key_header MATCHES "kUpdateSigningPublicKey\\[\\] = \"([0-9a-fA-F]+)\"")
    message(FATAL_ERROR "cannot read kUpdateSigningPublicKey from ${SIGNING_KEY_HEADER}")
endif()
list(APPEND forbidden_ascii "${CMAKE_MATCH_1}")

# UI and URL literals are wide strings (L"...").
set(forbidden_wide
    "github.com/phatMT97/VKey/issues"
    "api.github.com"
    "releases/download"
    "releases/latest"
    "SignPath Foundation"
)

# The package ships without the VC++ redistributable: a dynamic CRT import in
# either binary (MSVCP140*.dll, VCRUNTIME140*.dll) would break a clean machine.
list(APPEND forbidden_ascii
    MSVCP140 msvcp140 Msvcp140
    VCRUNTIME140 vcruntime140 VCRuntime140
)

# Both shipped binaries get the same gate.
foreach(binary IN ITEMS EXE TSF)
    file(READ "${${binary}}" bin_hex HEX)
    foreach(needle IN LISTS forbidden_ascii)
        string(HEX "${needle}" needle_hex)
        string(FIND "${bin_hex}" "${needle_hex}" pos)
        if(NOT pos EQUAL -1)
            list(APPEND failures "${binary} ${${binary}} contains ASCII '${needle}'")
        endif()
    endforeach()
    foreach(needle IN LISTS forbidden_wide)
        _vkey_utf16le_hex("${needle}" needle_hex)
        string(FIND "${bin_hex}" "${needle_hex}" pos)
        if(NOT pos EQUAL -1)
            list(APPEND failures "${binary} ${${binary}} contains UTF-16 '${needle}'")
        endif()
    endforeach()
endforeach()

if(failures)
    list(JOIN failures "\n  " report)
    message(FATAL_ERROR "Offline Classic audit failed:\n  ${report}")
endif()
message(STATUS "Offline Classic audit passed: ${EXE}")
