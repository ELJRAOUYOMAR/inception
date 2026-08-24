#!/bin/bash
# mariadb healtcheck - uses root passwrd from docker secrets
mariadb-admin ping -h localhost -u root -p"$(cat /run/secrets/db_root_password)" --silent 2>/dev/null