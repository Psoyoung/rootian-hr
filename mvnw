#!/bin/sh
# ----------------------------------------------------------------------------
# Licensed to the Apache Software Foundation (ASF) under one
# or more contributor license agreements.  See the NOTICE file
# distributed with this work for additional information
# regarding copyright ownership.  The ASF licenses this file
# to you under the Apache License, Version 2.0 (the
# "License"); you may not use this file except in compliance
# with the License.  You may obtain a copy of the License at
#
#    http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing,
# software distributed under the License is distributed on an
# "AS IS" BASIS, WITHOUT WARRANTIES OR CONDITIONS OF ANY
# KIND, either express or implied.  See the License for the
# specific language governing permissions and limitations
# under the License.
# ----------------------------------------------------------------------------

# ----------------------------------------------------------------------------
# Apache Maven Wrapper startup batch script, version 3.3.2
# ----------------------------------------------------------------------------

set -e

# Find the project basedir
findBaseDir () {
    EXEC_DIR="$(pwd)"
    WDIR="${EXEC_DIR}"
    while [ "$(dirname "${WDIR}")" != "${WDIR}" ]; do
        if [ -f "${WDIR}/.mvn/wrapper/maven-wrapper.properties" ]; then
            BASE_DIR="${WDIR}"
            return 0
        fi
        WDIR="$(dirname "${WDIR}")"
    done
    if [ -f "${EXEC_DIR}/.mvn/wrapper/maven-wrapper.properties" ]; then
        BASE_DIR="${EXEC_DIR}"
        return 0
    fi
    echo "ERROR: Failed to find maven wrapper properties file" >&2
    exit 1
}

findBaseDir

MAVEN_PROJECTBASEDIR="${BASE_DIR}"

MAVEN_WRAPPER_PROPERTIES="${MAVEN_PROJECTBASEDIR}/.mvn/wrapper/maven-wrapper.properties"

DISTRIBUTION_URL=$(grep "distributionUrl" "${MAVEN_WRAPPER_PROPERTIES}" | cut -d= -f2-)
MAVEN_WRAPPER_JAR="${MAVEN_PROJECTBASEDIR}/.mvn/wrapper/maven-wrapper.jar"

# Use JAVA_HOME if set, otherwise use java from PATH
if [ -n "${JAVA_HOME}" ]; then
    JAVA_CMD="${JAVA_HOME}/bin/java"
else
    JAVA_CMD="java"
fi

# Check if maven-wrapper.jar exists, if not download it
if [ ! -f "${MAVEN_WRAPPER_JAR}" ]; then
    echo "Downloading Maven Wrapper..."
    WRAPPER_URL=$(grep "wrapperUrl" "${MAVEN_WRAPPER_PROPERTIES}" | cut -d= -f2-)
    if command -v curl > /dev/null; then
        curl -o "${MAVEN_WRAPPER_JAR}" "${WRAPPER_URL}" -f -L
    elif command -v wget > /dev/null; then
        wget -O "${MAVEN_WRAPPER_JAR}" "${WRAPPER_URL}"
    else
        echo "Neither curl nor wget found. Cannot download Maven Wrapper." >&2
        exit 1
    fi
fi

exec "${JAVA_CMD}" -jar "${MAVEN_WRAPPER_JAR}" \
    --baseDir "${MAVEN_PROJECTBASEDIR}" \
    --no-transfer-progress \
    "$@"
