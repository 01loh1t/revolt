#!/bin/sh
set -e
# API: internal only, seeds its SQLite database from data/seed on start
cd /app/api
ASPNETCORE_URLS=http://127.0.0.1:5012 dotnet PowerCheck.Api.dll &
# Website: public, on the port the host gives us
cd /app/web
export ApiBaseUrl=http://127.0.0.1:5012/
export UseMockApi=false
exec env ASPNETCORE_URLS=http://0.0.0.0:${PORT:-8080} dotnet PowerCheck.Web.dll
