# FindMariaDB.cmake
# Copyright (C) 2026 Manuel Sainz de Baranda y Goñi.
# This "find module" is distributed as public domain software.

#[=======================================================================[.rst:
FindMariaDB
-----------

Find the MariaDB Connector/C client library and headers.

This module searches only for MariaDB Connector/C.  MySQL client headers and
``libmysqlclient`` are rejected; use ``FindMySQL`` for the Oracle MySQL client.

Result variables
^^^^^^^^^^^^^^^^

This module will set the following variables in your project:

``MariaDB_FOUND``
  ``TRUE`` if MariaDB Connector/C was found.

``MariaDB_VERSION``
  Version of MariaDB Connector/C reported by its headers.

``MariaDB_INCLUDE_DIRS``
  Include directories needed to use the client library.

``MariaDB_LIBRARIES``
  Libraries needed to link the client library.

Imported targets
^^^^^^^^^^^^^^^^

``MariaDB::MariaDB``
  The MariaDB Connector/C client library.

Cache variables
^^^^^^^^^^^^^^^

``MariaDB_ROOT``
  Optional root directory of a MariaDB installation.

``MariaDB_INCLUDE_DIR``
  Directory containing ``mysql.h`` and ``mariadb_version.h``.

``MariaDB_LIBRARY``
  Path to the client library.

#]=======================================================================]

include(FindPackageHandleStandardArgs)

function(_MariaDB_is_include_dir _dir _result)
	set(${_result} FALSE PARENT_SCOPE)

	if(NOT EXISTS "${_dir}/mysql.h" OR NOT EXISTS "${_dir}/mariadb_version.h")
		return()
	endif()

	file(READ "${_dir}/mysql.h" _mysql_h)

	if(_mysql_h MATCHES "LIBMYSQL_VERSION_ID" AND NOT _mysql_h MATCHES "LIBMARIADB")
		return()
	endif()

	set(_mysql_version_h "")

	if(EXISTS "${_dir}/mysql_version.h")
		file(READ "${_dir}/mysql_version.h" _mysql_version_h)
	endif()

	if(NOT _mysql_h MATCHES "LIBMARIADB" AND
		NOT _mysql_version_h MATCHES "mariadb_version.h")
		return()
	endif()

	set(${_result} TRUE PARENT_SCOPE)
endfunction()

function(_MariaDB_read_version _dir _result)
	set(_version_h "")

	if(EXISTS "${_dir}/mariadb_version.h")
		file(READ "${_dir}/mariadb_version.h" _version_h)
	endif()

	if(_version_h MATCHES "MARIADB_PACKAGE_VERSION[ \t]+\"([^\"]+)\"")
		set(${_result} "${CMAKE_MATCH_1}" PARENT_SCOPE)
	elseif(_version_h MATCHES "MARIADB_PACKAGE_VERSION_ID[ \t]+([0-9]+)")
		set(_id "${CMAKE_MATCH_1}")
		math(EXPR _major "${_id} / 10000")
		math(EXPR _minor "(${_id} / 100) % 100")
		math(EXPR _patch "${_id} % 100")
		set(${_result} "${_major}.${_minor}.${_patch}" PARENT_SCOPE)
	else()
		set(${_result} "" PARENT_SCOPE)
	endif()
endfunction()

find_package(PkgConfig QUIET)

if(PKG_CONFIG_FOUND)
	pkg_check_modules(PC_MariaDB QUIET libmariadb)
endif()

set(_MariaDB_INCLUDE_HINTS "")

if(MariaDB_ROOT)
	list(APPEND _MariaDB_INCLUDE_HINTS "${MariaDB_ROOT}")
endif()

if(DEFINED ENV{MariaDB_ROOT})
	list(APPEND _MariaDB_INCLUDE_HINTS "$ENV{MariaDB_ROOT}")
endif()

if(NOT MariaDB_ROOT AND NOT DEFINED ENV{MariaDB_ROOT})
	foreach(_dir ${PC_MariaDB_INCLUDE_DIRS})
		_MariaDB_is_include_dir("${_dir}" _MariaDB_valid_include)

		if(_MariaDB_valid_include)
			set(	MariaDB_INCLUDE_DIR "${_dir}" CACHE PATH
				"Directory containing mariadb_version.h and mysql.h." FORCE)

			break()
		endif()
	endforeach()
endif()

find_path(
	MariaDB_INCLUDE_DIR
	NAMES mariadb_version.h
	HINTS ${_MariaDB_INCLUDE_HINTS}
	PATH_SUFFIXES include/mariadb include/mysql mariadb mysql include
	DOC "Directory containing mariadb_version.h and mysql.h.")

if(MariaDB_INCLUDE_DIR)
	_MariaDB_is_include_dir("${MariaDB_INCLUDE_DIR}" _MariaDB_valid_include)

	if(NOT _MariaDB_valid_include)
		message(STATUS
			"FindMariaDB: ignoring MySQL or incompatible headers at "
			"${MariaDB_INCLUDE_DIR}")

		set(	MariaDB_INCLUDE_DIR "MariaDB_INCLUDE_DIR-NOTFOUND" CACHE PATH
			"Directory containing mariadb_version.h and mysql.h." FORCE)
	endif()
endif()

set(_MariaDB_LIBRARY_HINTS "")

if(MariaDB_ROOT)
	list(APPEND _MariaDB_LIBRARY_HINTS "${MariaDB_ROOT}")
endif()

if(DEFINED ENV{MariaDB_ROOT})
	list(APPEND _MariaDB_LIBRARY_HINTS "$ENV{MariaDB_ROOT}")
endif()

list(APPEND _MariaDB_LIBRARY_HINTS ${PC_MariaDB_LIBRARY_DIRS})

if(WIN32)
	set(_MariaDB_LIBRARY_NAMES mariadb libmariadb mariadbclient)
else()
	set(_MariaDB_LIBRARY_NAMES mariadb mariadbclient)
endif()

find_library(
	MariaDB_LIBRARY
	NAMES ${_MariaDB_LIBRARY_NAMES}
	HINTS ${_MariaDB_LIBRARY_HINTS}
	PATH_SUFFIXES lib/mariadb lib/mysql lib mariadb mysql
	DOC "Path to the MariaDB Connector/C library.")

if(MariaDB_LIBRARY)
	get_filename_component(_MariaDB_REAL_LIBRARY "${MariaDB_LIBRARY}" REALPATH)
	get_filename_component(_MariaDB_LIBRARY_NAME "${_MariaDB_REAL_LIBRARY}" NAME)
	string(TOLOWER "${_MariaDB_LIBRARY_NAME}" _MariaDB_LIBRARY_NAME)

	if(NOT _MariaDB_LIBRARY_NAME MATCHES "mariadb")
		message(STATUS
			"FindMariaDB: ignoring non-MariaDB client library at "
			"${MariaDB_LIBRARY}")

		set(	MariaDB_LIBRARY "MariaDB_LIBRARY-NOTFOUND" CACHE FILEPATH
			"Path to the MariaDB Connector/C library." FORCE)
	endif()
endif()

set(MariaDB_VERSION "")

if(MariaDB_INCLUDE_DIR)
	_MariaDB_read_version("${MariaDB_INCLUDE_DIR}" MariaDB_VERSION)
endif()

find_package_handle_standard_args(
	MariaDB
	REQUIRED_VARS MariaDB_INCLUDE_DIR MariaDB_LIBRARY
	VERSION_VAR MariaDB_VERSION)

if(MariaDB_FOUND AND NOT TARGET MariaDB::MariaDB)
	add_library(MariaDB::MariaDB UNKNOWN IMPORTED)

	set_target_properties(
		MariaDB::MariaDB PROPERTIES
		IMPORTED_LOCATION "${MariaDB_LIBRARY}"
		INTERFACE_INCLUDE_DIRECTORIES "${MariaDB_INCLUDE_DIR}")
endif()

set(MariaDB_INCLUDE_DIRS "${MariaDB_INCLUDE_DIR}")
set(MariaDB_LIBRARIES "${MariaDB_LIBRARY}")

mark_as_advanced(MariaDB_INCLUDE_DIR MariaDB_LIBRARY)

unset(_dir)
unset(_MariaDB_INCLUDE_HINTS)
unset(_MariaDB_LIBRARY_HINTS)
unset(_MariaDB_LIBRARY_NAMES)
unset(_MariaDB_LIBRARY_NAME)
unset(_MariaDB_REAL_LIBRARY)
unset(_MariaDB_valid_include)

# FindMariaDB.cmake EOF
