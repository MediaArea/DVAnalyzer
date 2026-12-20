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

temp_directory="$(mktemp -d)"
trap 'rm -rf -- "${temp_directory}"' EXIT

#-----------------------------------------------------------------------
# Source archives
pushd "${temp_directory}"
    cp -r "${release_directory}/.." DVAnalyzer

    # Remove what is not wanted
    rm -rf DVAnalyzer/.git*
    rm -rf DVAnalyzer/.cvsignore
    rm -rf DVAnalyzer/Release/source
    rm -rf DVAnalyzer/Release/obs

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "dvanalyzer_${version}.tar.gz" DVAnalyzer
    BZIP=-9 tar -cj --owner=root --group=root -f "dvanalyzer_${version}.tar.bz2" DVAnalyzer
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "dvanalyzer_${version}.tar.xz" DVAnalyzer
popd

#-----------------------------------------------------------------------
# Dependencies
pushd "${temp_directory}"
    git clone --depth 1 https://github.com/MediaArea/zlib zlib
popd

#-----------------------------------------------------------------------
# Unix CLI archives
pushd "${temp_directory}"
    mkdir DVAnalyzer_CLI_GNU_FromSource
    pushd DVAnalyzer_CLI_GNU_FromSource
        cp -r "${release_directory}/.." DVAnalyzer
        cp -r "${release_directory}/../../ZenLib" ZenLib
        cp -r "${release_directory}/../../MediaInfoLib" MediaInfoLib

        # Script preparation
        mv DVAnalyzer/Project/GNU/CLI/AddThisToRoot_CLI_compile.sh CLI_Compile.sh
        chmod +x CLI_Compile.sh
        chmod +x DVAnalyzer/Project/GNU/CLI/autogen.sh
        chmod +x DVAnalyzer/Project/Mac/BR_extension_CLI.sh
        chmod +x DVAnalyzer/Project/Mac/mkdmg.sh
        chmod +x ZenLib/Project/GNU/Library/autogen.sh
        chmod +x MediaInfoLib/Project/GNU/Library/autogen.sh

        # zlib build script
        mkdir -p Shared/Project/zlib
        mv MediaInfoLib/Project/zlib/Compile.sh Shared/Project/zlib
        rm -rf MediaInfoLib/Project/zlib

        # Remove what is not wanted
        rm -rf DVAnalyzer/.git*
        rm -rf DVAnalyzer/.cvsignore
        rm -rf DVAnalyzer/Release/source
        rm -rf DVAnalyzer/Release/obs
        rm -f DVAnalyzer/History_GUI.txt
        rm -rf DVAnalyzer/debian
        rm -rf DVAnalyzer/Project/GNU/GUI
        rm -rf DVAnalyzer/Project/MSVC2015
        rm -rf DVAnalyzer/Project/MSVC2017
        rm -rf DVAnalyzer/Project/MSVC2022
        rm -rf DVAnalyzer/Project/OBS
        rm -rf DVAnalyzer/Project/QtCreator
        rm -f DVAnalyzer/Project/Mac/*_GUI.sh
        rm -rf DVAnalyzer/Source/GUI
        rm -rf DVAnalyzer/Source/Install
        rm -rf ZenLib/.git*
        rm -rf ZenLib/debian
        rm -rf ZenLib/Project/OBS
        rm -rf ZenLib/Project/BCB ZenLib/Project/Coverity
        rm -rf ZenLib/Project/MSVC2022 ZenLib/Project/MSVC2026
        rm -rf ZenLib/Source/Doc ZenLib/Source/Example
        rm -rf MediaInfoLib/.git*
        rm -rf MediaInfoLib/debian
        rm -rf MediaInfoLib/Project/OBS
        rm -rf MediaInfoLib/Project/Solaris
        rm -rf MediaInfoLib/Project/MSCS2008 MediaInfoLib/Project/MSCS2010 MediaInfoLib/Project/MSJS MediaInfoLib/Project/MSVB MediaInfoLib/Project/MSVB2010
        rm -rf MediaInfoLib/Project/MSVC2022 MediaInfoLib/Project/MSVC2026
        rm -rf MediaInfoLib/Project/BCB MediaInfoLib/Project/Coverity MediaInfoLib/Project/Delphi MediaInfoLib/Project/Java MediaInfoLib/Project/NetBeans MediaInfoLib/Project/PureBasic

        # Autotools
        pushd ZenLib/Project/GNU/Library
            ./autogen.sh
        popd
        pushd MediaInfoLib/Project/GNU/Library
            ./autogen.sh
        popd
        pushd DVAnalyzer/Project/GNU/CLI
            ./autogen.sh
        popd

        # Doxygen
        pushd MediaInfoLib/Source/Doc
            doxygen
        popd
    popd

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "DVAnalyzer_CLI_${version}_GNU_FromSource.tar.gz" DVAnalyzer_CLI_GNU_FromSource
    BZIP=-9 tar -cj --owner=root --group=root -f "DVAnalyzer_CLI_${version}_GNU_FromSource.tar.bz2" DVAnalyzer_CLI_GNU_FromSource
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "DVAnalyzer_CLI_${version}_GNU_FromSource.tar.xz" DVAnalyzer_CLI_GNU_FromSource
popd

#-----------------------------------------------------------------------
# Unix GUI archives
pushd "${temp_directory}"
    mkdir DVAnalyzer_GUI_GNU_FromSource
    pushd DVAnalyzer_GUI_GNU_FromSource
        cp -r "${release_directory}/.." DVAnalyzer
        cp -r "${release_directory}/../../ZenLib" ZenLib
        cp -r "${release_directory}/../../MediaInfoLib" MediaInfoLib

        # Script preparation
        mv DVAnalyzer/Project/QtCreator/AddThisToRoot_GUI_compile.sh GUI_Compile.sh
        chmod +x GUI_Compile.sh
        chmod +x DVAnalyzer/Project/QtCreator/prepare
        chmod +x DVAnalyzer/Project/GNU/GUI/autogen.sh
        chmod +x DVAnalyzer/Project/Mac/BR_extension_GUI.sh
        chmod +x DVAnalyzer/Project/Mac/mkdmg.sh
        chmod +x ZenLib/Project/GNU/Library/autogen.sh
        chmod +x MediaInfoLib/Project/GNU/Library/autogen.sh

        # zlib build script
        mkdir -p Shared/Project/zlib
        mv MediaInfoLib/Project/zlib/Compile.sh Shared/Project/zlib
        rm -rf MediaInfoLib/Project/zlib

        # Remove what is not wanted
        rm -rf DVAnalyzer/.git*
        rm -rf DVAnalyzer/.cvsignore
        rm -rf DVAnalyzer/Release/source
        rm -rf DVAnalyzer/Release/obs
        rm -f DVAnalyzer/History_CLI.txt
        rm -rf DVAnalyzer/debian
        rm -rf DVAnalyzer/Project/GNU/CLI
        rm -rf DVAnalyzer/Project/MSVC2015
        rm -rf DVAnalyzer/Project/MSVC2017
        rm -rf DVAnalyzer/Project/MSVC2022
        rm -rf DVAnalyzer/Project/OBS
        rm -f DVAnalyzer/Project/Mac/*_CLI.sh
        rm -rf DVAnalyzer/Source/CLI
        rm -rf DVAnalyzer/Source/Install
        rm -rf ZenLib/.git*
        rm -rf ZenLib/debian
        rm -rf ZenLib/Project/OBS
        rm -rf ZenLib/Project/BCB ZenLib/Project/Coverity
        rm -rf ZenLib/Project/MSVC2022 ZenLib/Project/MSVC2026
        rm -rf ZenLib/Source/Doc ZenLib/Source/Example
        rm -rf MediaInfoLib/.git*
        rm -rf MediaInfoLib/debian
        rm -rf MediaInfoLib/Project/OBS
        rm -rf MediaInfoLib/Project/Solaris
        rm -rf MediaInfoLib/Project/MSCS2008 MediaInfoLib/Project/MSCS2010 MediaInfoLib/Project/MSJS MediaInfoLib/Project/MSVB MediaInfoLib/Project/MSVB2010
        rm -rf MediaInfoLib/Project/MSVC2022 MediaInfoLib/Project/MSVC2026
        rm -rf MediaInfoLib/Project/BCB MediaInfoLib/Project/Coverity MediaInfoLib/Project/Delphi MediaInfoLib/Project/Java MediaInfoLib/Project/NetBeans MediaInfoLib/Project/PureBasic

        # Autotools
        pushd ZenLib/Project/GNU/Library
            ./autogen.sh
        popd
        pushd MediaInfoLib/Project/GNU/Library
            ./autogen.sh
        popd

        # Doxygen
        pushd MediaInfoLib/Source/Doc
            doxygen
        popd
    popd

    # Make source archives
    GZIP=-9 tar -cz --owner=root --group=root -f "DVAnalyzer_GUI_${version}_GNU_FromSource.tar.gz" DVAnalyzer_GUI_GNU_FromSource
    BZIP=-9 tar -cj --owner=root --group=root -f "DVAnalyzer_GUI_${version}_GNU_FromSource.tar.bz2" DVAnalyzer_GUI_GNU_FromSource
    XZ_OPT=-9e tar -cJ --owner=root --group=root -f "DVAnalyzer_GUI_${version}_GNU_FromSource.tar.xz" DVAnalyzer_GUI_GNU_FromSource
popd

#-----------------------------------------------------------------------
# All inclusive archive (Windows)
pushd "${temp_directory}"
    mkdir dvanalyzer_AllInclusive
    pushd dvanalyzer_AllInclusive
        cp -r "${release_directory}/.." DVAnalyzer
        cp -r "${release_directory}/../../ZenLib" ZenLib
        cp -r "${release_directory}/../../MediaInfoLib" MediaInfoLib
        cp -r "${temp_directory}/zlib" zlib
        rm -rf zlib/.git zlib/examples zlib/doc
        mv MediaInfoLib/Project/zlib/projects zlib
        rm -rf MediaInfoLib/Project/zlib

        # Remove what is not wanted
        rm -rf DVAnalyzer/.git*
        rm -rf DVAnalyzer/.cvsignore
        rm -rf DVAnalyzer/Release/source
        rm -rf DVAnalyzer/Release/obs
        rm -rf DVAnalyzer/debian
        rm -rf MediaInfoLib/.git*
        rm -rf MediaInfoLib/debian
        rm -rf MediaInfoLib/Project/OBS
        rm -rf ZenLib/.git*
        rm -rf ZenLib/debian
        rm -rf ZenLib/Project/OBS
    popd

    7za a -t7z -mx=9 -bd "dvanalyzer_${version}_AllInclusive.7z" dvanalyzer_AllInclusive
popd

#-----------------------------------------------------------------------
# Copy the source packages to the source directory
mkdir -p "${release_directory}/source"
cp "${temp_directory}/dvanalyzer_${version}.tar.gz" "${release_directory}/source"
cp "${temp_directory}/dvanalyzer_${version}.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/dvanalyzer_${version}.tar.xz" "${release_directory}/source"
cp "${temp_directory}/dvanalyzer_${version}_AllInclusive.7z" "${release_directory}/source"
cp "${temp_directory}/DVAnalyzer_CLI_${version}_GNU_FromSource.tar.gz" "${release_directory}/source"
cp "${temp_directory}/DVAnalyzer_CLI_${version}_GNU_FromSource.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/DVAnalyzer_CLI_${version}_GNU_FromSource.tar.xz" "${release_directory}/source"
cp "${temp_directory}/DVAnalyzer_GUI_${version}_GNU_FromSource.tar.gz" "${release_directory}/source"
cp "${temp_directory}/DVAnalyzer_GUI_${version}_GNU_FromSource.tar.bz2" "${release_directory}/source"
cp "${temp_directory}/DVAnalyzer_GUI_${version}_GNU_FromSource.tar.xz" "${release_directory}/source"
