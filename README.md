# <sub><img src="https://zxe.io/assets/images/cmake-icon.svg" height="48" width="48"></sub> CMake Modules

This is a collection of CMake [find-modules](https://cmake.org/cmake/help/latest/manual/cmake-packages.7.html#find-module-packages) for third-party libraries and tools used by my projects. Each module locates the corresponding headers, libraries or programs, exposes standard result variables and, when applicable, an imported target, so projects can use [`find_package`](https://cmake.org/cmake/help/latest/command/find_package.html) without duplicating discovery logic. Each module also includes its own documentation embedded in its header, written in reStructuredText, describing the result and cache variables and the imported targets it provides. The modules can be reused by adding this repository to [`CMAKE_MODULE_PATH`](https://cmake.org/cmake/help/latest/variable/CMAKE_MODULE_PATH.html) or by downloading an individual module.

## Contents

* [`FindBreathe.cmake`](CMake/FindBreathe.cmake) — Finds [Breathe](https://www.breathe-doc.org), the Sphinx extension for Doxygen documentation.
* [`FindMariaDB.cmake`](CMake/FindMariaDB.cmake) — Finds [MariaDB](https://mariadb.org) Connector/C and provides the `MariaDB::MariaDB` target.
* [`FindMySQL.cmake`](CMake/FindMySQL.cmake) — Finds the Oracle [MySQL](https://mysql.com) client library and provides the `MySQL::MySQL` target.
* [`FindOracle.cmake`](CMake/FindOracle.cmake) — Finds the [Oracle](https://www.oracle.com/database/technologies/instant-client.html) Call Interface (OCI) headers and client library and provides the `Oracle::Oracle` target.
* [`FindSphinx.cmake`](CMake/FindSphinx.cmake) — Finds the [Sphinx](https://www.sphinx-doc.org) documentation tools.
* [`FindZeta.cmake`](CMake/FindZeta.cmake) — Finds the [Zeta](https://github.com/redcode/Zeta) library and provides the `Zeta` target.

Each module can also be downloaded directly from `https://zxe.io/cmake/<module>` (for example, `https://zxe.io/cmake/FindMySQL.cmake`), which is convenient for CI workflows and scripts.

## License

All modules in this repository are public domain.
