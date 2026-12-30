# FindOracle.cmake
# Copyright (C) 2026 Manuel Sainz de Baranda y Goñi.
# This "find module" is distributed as public domain software.

#[=======================================================================[.rst:
FindOracle
----------

Find the Oracle Call Interface (OCI) headers and client library.

The module searches for Oracle Instant Client (or a full Oracle client
installation) using ``Oracle_ROOT``, ``ORACLE_HOME``, ``OCI_INCLUDE_DIR`` and
``OCI_LIBRARY_DIR`` as hints.

Result variables
^^^^^^^^^^^^^^^^

This module will set the following variables in your project:

``Oracle_FOUND``
  ``TRUE`` if the OCI headers and client library were found.

``Oracle_VERSION``
  Version of OCI reported by ``ociver.h``.

``Oracle_INCLUDE_DIRS``
  Include directories needed to use OCI.

``Oracle_LIBRARIES``
  Libraries needed to link OCI.

Imported targets
^^^^^^^^^^^^^^^^

``Oracle::Oracle``
  The Oracle OCI client library.

Cache variables
^^^^^^^^^^^^^^^

``Oracle_ROOT``
  Optional root directory of an Oracle client installation.

``Oracle_INCLUDE_DIR``
  Directory containing ``oci.h`` and ``ociver.h``.

``Oracle_LIBRARY``
  Path to the OCI client library.

#]=======================================================================]

include(FindPackageHandleStandardArgs)

function(_Oracle_is_include_dir _dir _result)
	set(${_result} FALSE PARENT_SCOPE)

	if(NOT EXISTS "${_dir}/oci.h" OR NOT EXISTS "${_dir}/ociver.h")
		return()
	endif()

	file(READ "${_dir}/oci.h" _oci_h)

	if(NOT _oci_h MATCHES "OCI_HTYPE_ENV")
		return()
	endif()

	set(${_result} TRUE PARENT_SCOPE)
endfunction()

function(_Oracle_read_version _dir _result)
	set(${_result} "" PARENT_SCOPE)

	if(NOT EXISTS "${_dir}/ociver.h")
		return()
	endif()

	file(READ "${_dir}/ociver.h" _ociver_h)

	if(_ociver_h MATCHES "OCI_MAJOR_VERSION[ \t]+([0-9]+)")
		set(_major "${CMAKE_MATCH_1}")
	else()
		return()
	endif()

	if(_ociver_h MATCHES "OCI_MINOR_VERSION[ \t]+([0-9]+)")
		set(_minor "${CMAKE_MATCH_1}")
	else()
		set(_minor "0")
	endif()

	set(${_result} "${_major}.${_minor}" PARENT_SCOPE)
endfunction()

set(_Oracle_INCLUDE_HINTS "")

foreach(_root ${Oracle_ROOT} $ENV{Oracle_ROOT} $ENV{ORACLE_HOME})
	if(_root)
		list(APPEND _Oracle_INCLUDE_HINTS "${_root}")
	endif()
endforeach()

foreach(_dir ${OCI_INCLUDE_DIR} $ENV{OCI_INCLUDE_DIR} $ENV{Oracle_INCLUDE_DIR})
	if(_dir)
		list(APPEND _Oracle_INCLUDE_HINTS "${_dir}")
	endif()
endforeach()

if(NOT Oracle_INCLUDE_DIR)
	if(DEFINED ENV{OCI_INCLUDE_DIR})
		_Oracle_is_include_dir("$ENV{OCI_INCLUDE_DIR}" _Oracle_valid_include)

		if(_Oracle_valid_include)
			set(	Oracle_INCLUDE_DIR "$ENV{OCI_INCLUDE_DIR}" CACHE PATH
				"Directory containing oci.h and ociver.h.")
		endif()
	endif()
endif()

find_path(
	Oracle_INCLUDE_DIR
	NAMES oci.h
	HINTS ${_Oracle_INCLUDE_HINTS}
	PATH_SUFFIXES sdk/include include include/oracle
	DOC "Directory containing oci.h and ociver.h.")

if(Oracle_INCLUDE_DIR)
	_Oracle_is_include_dir("${Oracle_INCLUDE_DIR}" _Oracle_valid_include)

	if(NOT _Oracle_valid_include)
		message(STATUS
			"FindOracle: ignoring incompatible headers at "
			"${Oracle_INCLUDE_DIR}")

		set(	Oracle_INCLUDE_DIR "Oracle_INCLUDE_DIR-NOTFOUND" CACHE PATH
			"Directory containing oci.h and ociver.h." FORCE)
	endif()
endif()

set(_Oracle_LIBRARY_HINTS "")

foreach(_root ${Oracle_ROOT} $ENV{Oracle_ROOT} $ENV{ORACLE_HOME})
	if(_root)
		list(APPEND _Oracle_LIBRARY_HINTS "${_root}")
	endif()
endforeach()

foreach(_dir ${OCI_LIBRARY_DIR} $ENV{OCI_LIBRARY_DIR} $ENV{Oracle_LIBRARY_DIR})
	if(_dir)
		list(APPEND _Oracle_LIBRARY_HINTS "${_dir}")
	endif()
endforeach()

if(WIN32)
	set(_Oracle_LIBRARY_NAMES oci)
else()
	set(_Oracle_LIBRARY_NAMES clntsh)
endif()

find_library(
	Oracle_LIBRARY
	NAMES ${_Oracle_LIBRARY_NAMES}
	HINTS ${_Oracle_LIBRARY_HINTS}
	PATH_SUFFIXES lib lib64 sdk/lib
	DOC "Path to the Oracle OCI client library.")

set(Oracle_VERSION "")

if(Oracle_INCLUDE_DIR)
	_Oracle_read_version("${Oracle_INCLUDE_DIR}" Oracle_VERSION)
endif()

find_package_handle_standard_args(
	Oracle
	REQUIRED_VARS Oracle_INCLUDE_DIR Oracle_LIBRARY
	VERSION_VAR Oracle_VERSION)

if(Oracle_FOUND AND NOT TARGET Oracle::Oracle)
	add_library(Oracle::Oracle UNKNOWN IMPORTED)

	set_target_properties(
		Oracle::Oracle PROPERTIES
		IMPORTED_LOCATION "${Oracle_LIBRARY}"
		INTERFACE_INCLUDE_DIRECTORIES "${Oracle_INCLUDE_DIR}")
endif()

set(Oracle_INCLUDE_DIRS "${Oracle_INCLUDE_DIR}")
set(Oracle_LIBRARIES "${Oracle_LIBRARY}")

mark_as_advanced(Oracle_INCLUDE_DIR Oracle_LIBRARY)

unset(_dir)
unset(_root)
unset(_major)
unset(_minor)
unset(_Oracle_INCLUDE_HINTS)
unset(_Oracle_LIBRARY_HINTS)
unset(_Oracle_LIBRARY_NAMES)
unset(_Oracle_valid_include)

# FindOracle.cmake EOF
