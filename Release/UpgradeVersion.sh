#!/bin/bash

##  Copyright (c) MediaArea.net SARL. All Rights Reserved.
 #
 #  Use of this source code is governed by a BSD-style license that can
 #  be found in the License.html file in the root of the source tree.
 ##

set -e # fail on any error

#-----------------------------------------------------------------------
# Usage
usage () {
    echo "Usage: ${0} [--mil-version version] [--zl-version version] version"
    exit 1
}

if [ "${#}" -lt 1 ]; then
    usage
fi

mil_version=""
zl_version=""
version_new=""
while [ "${#}" -gt 0 ]; do
    case "${1}" in
        --mil-version)
            if [ "${#}" -lt 2 ]; then
                echo "Error: --mil-version requires a version"
                exit 1
            fi
            mil_version="${2}"
            shift 2
            ;;
        --zl-version)
            if [ "${#}" -lt 2 ]; then
                echo "Error: --zl-version requires a version"
                exit 1
            fi
            zl_version="${2}"
            shift 2
            ;;
        *)
            if [ -n "${version_new}" ]; then
                echo "Error: too many arguments"
                usage
            fi
            version_new="${1}"
            shift
            ;;
    esac
done

if [ -z "${version_new}" ]; then
    usage
fi

if ! [[ "${version_new}" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?(\.[0-9]+)?$ ]] ; then
    echo "Error: version must be in the format Major.Minor[.Build[.Patch]]"
    exit 1
fi

if [ -n "${mil_version}" ] && ! [[ "${mil_version}" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?(\.[0-9]+)?$ ]] ; then
    echo "Error: MediaInfoLib version must be in the format Major.Minor[.Build[.Patch]]"
    exit 1
fi

if [ -n "${zl_version}" ] && ! [[ "${zl_version}" =~ ^[0-9]+\.[0-9]+(\.[0-9]+)?(\.[0-9]+)?$ ]] ; then
    echo "Error: ZenLib version must be in the format Major.Minor[.Build[.Patch]]"
    exit 1
fi

#-----------------------------------------------------------------------
# Setup
release_directory="$(realpath -- "$(dirname -- "${BASH_SOURCE[0]}")")"
version_new_major="$(echo "${version_new}" | cut -d. -f1)"
version_new_minor="$(echo "${version_new}" | cut -d. -f2)"
version_new_build="$(echo "${version_new}" | cut -d. -f3)"
version_new_patch="$(echo "${version_new}" | cut -d. -f4)"
version_old="$(<"${release_directory}/../Project/version.txt")"
version_old_major="$(echo "${version_old}" | cut -d. -f1)"
version_old_minor="$(echo "${version_old}" | cut -d. -f2)"
version_old_build="$(echo "${version_old}" | cut -d. -f3)"
version_old_patch="$(echo "${version_old}" | cut -d. -f4)"

#-----------------------------------------------------------------------
# Processing versions with dots
files_dot=(
    "${release_directory}/../Project/version.txt"
    "${release_directory}/../Project/GNU/GUI/dvanalyzer-gui.metainfo.xml"
    "${release_directory}/../Project/Mac/Info.plist"
    "${release_directory}/../Source/Common/Common_About.cpp"
    "${release_directory}/../Source/Install/AVPS_DV_Analyzer_GUI_Windows_i386.nsi"
    "${release_directory}/../Source/Install/AVPS_DV_Analyzer_GUI_Windows_x64.nsi"
)

for file in "${files_dot[@]}" ; do
   sed -i "s/${version_old//./\\.}/${version_new}/g" "${file}"
done

#-----------------------------------------------------------------------
# OBS packaging files (.spec, .dsc, PKGBUILD)
dvanalyzer_spec="${release_directory}/../Project/OBS/dvanalyzer.spec"
sed -i "s/%global dvanalyzer_version\(\s\+\)[0-9.-]\+/%global dvanalyzer_version\1${version_new}/" "${dvanalyzer_spec}"

dvanalyzer_dsc="${release_directory}/../Project/OBS/dvanalyzer.dsc"
sed -i "s/^Version: [0-9.-]\+/Version: ${version_new}-1/" "${dvanalyzer_dsc}"
sed -i "s/^DEBTRANSFORM-TAR: dvanalyzer_[0-9.-]\+\.tar\.xz/DEBTRANSFORM-TAR: dvanalyzer_${version_new}.tar.xz/" "${dvanalyzer_dsc}"

dvanalyzer_pkgbuild="${release_directory}/../Project/OBS/PKGBUILD"
sed -i "s/^pkgver=[0-9.-]\+/pkgver=${version_new}/" "${dvanalyzer_pkgbuild}"

#-----------------------------------------------------------------------
# Processing rc version4
files_rc=(
    "${release_directory}/../Project/MSVC2015/CLI/AVPS_DV_Analyzer_CLI.rc"
    "${release_directory}/../Project/MSVC2015/GUI/AVPS_DV_Analyzer_GUI.rc"
    "${release_directory}/../Project/MSVC2017/CLI/AVPS_DV_Analyzer_CLI.rc"
    "${release_directory}/../Project/MSVC2017/GUI/AVPS_DV_Analyzer_GUI.rc"
    "${release_directory}/../Project/MSVC2022/CLI/AVPS_DV_Analyzer_CLI.rc"
    "${release_directory}/../Project/QtCreator/dvanalyzer-gui.rc"
)

for file in "${files_rc[@]}" ; do
    sed -i "s/${version_old_major}\.${version_old_minor}\.${version_old_build:-0}\.${version_old_patch:-0}/${version_new_major}.${version_new_minor}.${version_new_build:-0}.${version_new_patch:-0}/g" "${file}"
done

for file in "${files_rc[@]}" ; do
    sed -i "s/${version_old_major},${version_old_minor},${version_old_build:-0},${version_old_patch:-0}/${version_new_major},${version_new_minor},${version_new_build:-0},${version_new_patch:-0}/g" "${file}"
done

#-----------------------------------------------------------------------
# Processing nsi VERSION4
files_nsi=(
    "${release_directory}/../Source/Install/AVPS_DV_Analyzer_GUI_Windows_i386.nsi"
    "${release_directory}/../Source/Install/AVPS_DV_Analyzer_GUI_Windows_x64.nsi"
)

if [ -n "${version_new_patch}" ] ; then
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}"/g' \
    "${files_nsi[@]}"
elif [ -n "${version_new_build}" ] ; then
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}.0"/g' \
    "${files_nsi[@]}"
else
    sed -i 's/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}[0-9.]*"/!define PRODUCT_VERSION4 "${PRODUCT_VERSION}.0.0"/g' \
    "${files_nsi[@]}"
fi

#-----------------------------------------------------------------------
# Processing metainfo.xml date
date_YYYY_MM_DD="$(LC_ALL=C date -u +%Y-%m-%d)"
sed -i "s/date=\"[0-9-]\+\"/date=\"${date_YYYY_MM_DD}\"/g" "${release_directory}/../Project/GNU/GUI/dvanalyzer-gui.metainfo.xml"

#-----------------------------------------------------------------------
# Update changelogs
date_rfc2822="$(LC_ALL=C date -u -R)"
debian_changelog="${release_directory}/../debian/changelog"
cat - <<EOF > "${debian_changelog}.new"
dvanalyzer (${version_new}-1) stable; urgency=medium

  * Update to version ${version_new}
  * See History.txt for more info

 -- MediaArea CI <info@mediaarea.net>  ${date_rfc2822}

EOF

sed -i "1e cat ${debian_changelog}.new" "${debian_changelog}"
rm -f "${debian_changelog}.new"

date_rpm="$(LC_ALL=C date -u '+%a %b %e %Y' | sed 's/  / /g')"
rpm_changelog="${release_directory}/../Project/OBS/dvanalyzer.changes"
cat - <<EOF > "${rpm_changelog}.new"
* ${date_rpm} MediaArea CI <info@mediaarea.net> - ${version_new}
- Version ${version_new}
- See History.txt for more info

EOF

sed -i "1e cat ${rpm_changelog}.new" "${rpm_changelog}"
rm -f "${rpm_changelog}.new"

#-----------------------------------------------------------------------
# Update the required MediaInfoLib version
if [ -n "${mil_version}" ] ; then
    sed -i "s/%global libmediainfo_version\(\s\+\)[0-9.-]\+/%global libmediainfo_version\1${mil_version}/" "${dvanalyzer_spec}"
    sed -i "s/libmediainfo-dev (>= [0-9.-]\+)/libmediainfo-dev (>= ${mil_version})/g" "${dvanalyzer_dsc}"
    sed -i "s/libmediainfo>=[0-9.-]\+/libmediainfo>=${mil_version}/g" "${dvanalyzer_pkgbuild}"
    sed -i "s/libmediainfo-dev (>= [0-9.-]\+)/libmediainfo-dev (>= ${mil_version})/g" "${release_directory}/../debian/control"
fi

#-----------------------------------------------------------------------
# Update the required ZenLib version
if [ -n "${zl_version}" ] ; then
    sed -i "s/%global libzen_version\(\s\+\)[0-9.-]\+/%global libzen_version\1${zl_version}/" "${dvanalyzer_spec}"
    sed -i "s/libzen-dev (>= [0-9.-]\+)/libzen-dev (>= ${zl_version})/g" "${dvanalyzer_dsc}"
    sed -i "s/libzen>=[0-9.-]\+/libzen>=${zl_version}/g" "${dvanalyzer_pkgbuild}"
    sed -i "s/libzen-dev (>= [0-9.-]\+)/libzen-dev (>= ${zl_version})/g" "${release_directory}/../debian/control"
fi
