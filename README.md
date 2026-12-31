# <sub><img src="https://zxe.io/assets/images/cmake-icon.svg" height="48" width="48"></sub> CMake Modules

This is a collection of CMake modules used by my projects. Each module includes its own documentation embedded in its header, written in reStructuredText, describing the input, result and cache variables, and the imported targets it provides.

All modules are also available for individual download at `https://zxe.io/cmake/<module>` (e.g., `https://zxe.io/cmake/FindMySQL.cmake`), which is especially convenient for CI workflows and scripts.

## Contents

* [`FindBreathe.cmake`](CMake/FindBreathe.cmake) — Finds [Breathe](https://www.breathe-doc.org), the Sphinx extension for Doxygen documentation.
* [`FindMariaDB.cmake`](CMake/FindMariaDB.cmake) — Finds [MariaDB](https://mariadb.org) Connector/C and provides the `MariaDB::MariaDB` target.
* [`FindMySQL.cmake`](CMake/FindMySQL.cmake) — Finds the Oracle [MySQL](https://mysql.com) client library and provides the `MySQL::MySQL` target.
* [`FindOracle.cmake`](CMake/FindOracle.cmake) — Finds the [Oracle](https://www.oracle.com/database/technologies/instant-client.html) Call Interface (OCI) headers and client library and provides the `Oracle::Oracle` target.
* [`FindSphinx.cmake`](CMake/FindSphinx.cmake) — Finds the [Sphinx](https://www.sphinx-doc.org) documentation tools.
* [`FindZeta.cmake`](CMake/FindZeta.cmake) — Finds the [Zeta](https://github.com/redcode/Zeta) library and provides the `Zeta` target.

## License

All modules in this repository are public domain.
