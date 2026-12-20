#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version="$(<"${release_directory}/../Project/version.txt")"

macosx_version_min="10.9"
artifact="DVAnalyzer_CLI_${version}_Mac.dmg"

#-----------------------------------------------------------------------
# Clean
rm -f "${release_directory}/${artifact}"

#-----------------------------------------------------------------------
# Build
pushd "${release_directory}/../.."
    ./CLI_Compile.sh --enable-arch-x86_64 --enable-arch-arm64 --with-macosx-version-min="${macosx_version_min}"

    binary="${release_directory}/../Project/GNU/CLI/dvanalyzer"

    architectures="$(lipo -archs "${binary}")"
    case " ${architectures} " in
        *" x86_64 "*) ;;
        *)
            echo "error: ${binary} has no x86_64 architecture" >&2
            exit 1
            ;;
    esac
    case " ${architectures} " in
        *" arm64 "*) ;;
        *)
            echo "error: ${binary} has no arm64 architecture" >&2
            exit 1
            ;;
    esac
popd

#-----------------------------------------------------------------------
# Package .pkg and .dmg
pushd "${release_directory}/../Project/Mac"
    sh ./mkdmg.sh DVAnalyzer cli "${version}"
popd

#-----------------------------------------------------------------------
# Copy artifact
mv "${release_directory}/../Project/Mac/${artifact}" "${release_directory}/"
