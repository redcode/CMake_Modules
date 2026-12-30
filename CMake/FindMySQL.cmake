# FindMySQL.cmake
# Copyright (C) 2021-2026 Manuel Sainz de Baranda y Goñi.
# This "find module" is distributed as public domain software.

#[=======================================================================[.rst:
FindMySQL
---------

Find the Oracle MySQL client library and headers.

This module searches only for the MySQL client distributed by Oracle.  MariaDB
Connector/C, including its compatibility headers and ``libmysqlclient``
symlinks, is rejected; use ``FindMariaDB`` for MariaDB.

Result variables
^^^^^^^^^^^^^^^^

This module will set the following variables in your project:

``MySQL_FOUND``
  ``TRUE`` if the MySQL client library was found.

``MySQL_VERSION``
  Version of the MySQL client reported by its headers.

``MySQL_INCLUDE_DIRS``
  Include directories needed to use the client library.

``MySQL_LIBRARIES``
  Libraries needed to link the client library.

Imported targets
^^^^^^^^^^^^^^^^

``MySQL::MySQL``
  The MySQL client library.

Cache variables
^^^^^^^^^^^^^^^

``MySQL_ROOT``
  Optional root directory of a MySQL installation.

``MySQL_INCLUDE_DIR``
  Directory containing ``mysql.h``.

``MySQL_LIBRARY``
  Path to the client library.

#]=======================================================================]

include(FindPackageHandleStandardArgs)

function(_MySQL_is_include_dir _dir _result)
	set(${_result} FALSE PARENT_SCOPE)

	if(NOT EXISTS "${_dir}/mysql.h" OR EXISTS "${_dir}/mariadb_version.h")
		return()
	endif()

	file(READ "${_dir}/mysql.h" _mysql_h)

	if(_mysql_h MATCHES "LIBMARIADB")
		return()
	endif()

	set(_version_h "")

	if(EXISTS "${_dir}/mysql_version.h")
		file(READ "${_dir}/mysql_version.h" _version_h)
	endif()

	if(NOT "${_mysql_h}${_version_h}" MATCHES "LIBMYSQL_VERSION_ID")
		return()
	endif()

	set(${_result} TRUE PARENT_SCOPE)
endfunction()

function(_MySQL_read_version _dir _result)
	set(_source "")

	foreach(_name mysql_version.h mysql.h)
		if(EXISTS "${_dir}/${_name}")
			file(READ "${_dir}/${_name}" _text)
			string(APPEND _source "\n${_text}")
		endif()
	endforeach()

	if(_source MATCHES "LIBMYSQL_VERSION[ \t]+\"([^\"]+)\"")
		set(${_result} "${CMAKE_MATCH_1}" PARENT_SCOPE)
	elseif(_source MATCHES "LIBMYSQL_VERSION_ID[ \t]+([0-9]+)")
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
	pkg_check_modules(PC_MySQL QUIET mysqlclient)
endif()

set(_MySQL_INCLUDE_HINTS "")

if(MySQL_ROOT)
	list(APPEND _MySQL_INCLUDE_HINTS "${MySQL_ROOT}")
endif()

if(DEFINED ENV{MySQL_ROOT})
	list(APPEND _MySQL_INCLUDE_HINTS "$ENV{MySQL_ROOT}")
endif()

if(NOT MySQL_ROOT AND NOT DEFINED ENV{MySQL_ROOT})
	foreach(_dir ${PC_MySQL_INCLUDE_DIRS})
		_MySQL_is_include_dir("${_dir}" _MySQL_valid_include)

		if(_MySQL_valid_include)
			set(	MySQL_INCLUDE_DIR "${_dir}" CACHE PATH
				"Directory containing mysql.h." FORCE)

			break()
		endif()
	endforeach()
endif()

find_path(
	MySQL_INCLUDE_DIR
	NAMES mysql.h
	HINTS ${_MySQL_INCLUDE_HINTS}
	PATH_SUFFIXES include/mysql mysql include
	DOC "Directory containing mysql.h.")

if(MySQL_INCLUDE_DIR)
	_MySQL_is_include_dir("${MySQL_INCLUDE_DIR}" _MySQL_valid_include)

	if(NOT _MySQL_valid_include)
		message(STATUS
			"FindMySQL: ignoring MariaDB or incompatible headers at "
			"${MySQL_INCLUDE_DIR}")

		set(	MySQL_INCLUDE_DIR "MySQL_INCLUDE_DIR-NOTFOUND" CACHE PATH
			"Directory containing mysql.h." FORCE)
	endif()
endif()

set(_MySQL_LIBRARY_HINTS "")

if(MySQL_ROOT)
	list(APPEND _MySQL_LIBRARY_HINTS "${MySQL_ROOT}")
endif()

if(DEFINED ENV{MySQL_ROOT})
	list(APPEND _MySQL_LIBRARY_HINTS "$ENV{MySQL_ROOT}")
endif()

list(APPEND _MySQL_LIBRARY_HINTS ${PC_MySQL_LIBRARY_DIRS})

if(WIN32)
	set(_MySQL_LIBRARY_NAMES mysqlclient libmysql)
else()
	set(_MySQL_LIBRARY_NAMES mysqlclient)
endif()

find_library(
	MySQL_LIBRARY
	NAMES ${_MySQL_LIBRARY_NAMES}
	HINTS ${_MySQL_LIBRARY_HINTS}
	PATH_SUFFIXES lib/mysql lib mysql
	DOC "Path to the MySQL client library.")

if(MySQL_LIBRARY)
	get_filename_component(_MySQL_REAL_LIBRARY "${MySQL_LIBRARY}" REALPATH)
	get_filename_component(_MySQL_LIBRARY_NAME "${_MySQL_REAL_LIBRARY}" NAME)
	string(TOLOWER "${_MySQL_LIBRARY_NAME}" _MySQL_LIBRARY_NAME)

	if(_MySQL_LIBRARY_NAME MATCHES "mariadb")
		message(STATUS
			"FindMySQL: ignoring MariaDB client library at "
			"${MySQL_LIBRARY}")

		set(	MySQL_LIBRARY "MySQL_LIBRARY-NOTFOUND" CACHE FILEPATH
			"Path to the MySQL client library." FORCE)
	endif()
endif()

set(MySQL_VERSION "")

if(MySQL_INCLUDE_DIR)
	_MySQL_read_version("${MySQL_INCLUDE_DIR}" MySQL_VERSION)
endif()

find_package_handle_standard_args(
	MySQL
	REQUIRED_VARS MySQL_INCLUDE_DIR MySQL_LIBRARY
	VERSION_VAR MySQL_VERSION)

if(MySQL_FOUND AND NOT TARGET MySQL::MySQL)
	add_library(MySQL::MySQL UNKNOWN IMPORTED)

	set_target_properties(
		MySQL::MySQL PROPERTIES
		IMPORTED_LOCATION "${MySQL_LIBRARY}"
		INTERFACE_INCLUDE_DIRECTORIES "${MySQL_INCLUDE_DIR}")
endif()

set(MySQL_INCLUDE_DIRS "${MySQL_INCLUDE_DIR}")
set(MySQL_LIBRARIES "${MySQL_LIBRARY}")

mark_as_advanced(MySQL_INCLUDE_DIR MySQL_LIBRARY)

unset(_dir)
unset(_MySQL_INCLUDE_HINTS)
unset(_MySQL_LIBRARY_HINTS)
unset(_MySQL_LIBRARY_NAMES)
unset(_MySQL_LIBRARY_NAME)
unset(_MySQL_REAL_LIBRARY)
unset(_MySQL_valid_include)

# FindMySQL.cmake EOF
