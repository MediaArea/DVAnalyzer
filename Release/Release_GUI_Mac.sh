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

artifact="DVAnalyzer_GUI_${version}_Mac.dmg"

#-----------------------------------------------------------------------
# Clean
rm -f "${release_directory}/${artifact}"

#-----------------------------------------------------------------------
# Build
pushd "${release_directory}/../.."
    ./GUI_Compile.sh
popd

#-----------------------------------------------------------------------
# Package the disk image
pushd "${release_directory}/../Project/Mac"
    sh ./mkdmg.sh "DV Analyzer" gui "${version}"
popd

#-----------------------------------------------------------------------
# Copy artifact
mv "${release_directory}/../Project/Mac/${artifact}" "${release_directory}/"
