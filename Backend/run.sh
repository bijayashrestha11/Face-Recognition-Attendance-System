#!/bin/sh
export FLASK_APP=main
export FLASK_ENV=development
export BUILD=dev  # dev, prod, staging
export JWT_SECRET_KEY="${JWT_SECRET_KEY:-super-secret-change-me}"
export MONGO_URI="${MONGO_URI:-mongodb://localhost:27017}"
flask run --no-debugger --host=0.0.0.0
