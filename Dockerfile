# One container runs both apps: the API on an internal port, the Blazor website on Render's $PORT.
FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY . .
RUN dotnet publish backend/PowerCheck.Api -c Release -o /out/api \
 && dotnet publish frontend/PowerCheck.Web -c Release -o /out/web

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /out /app
COPY deploy/start.sh /app/start.sh
RUN chmod +x /app/start.sh
# Render terminates HTTPS in front of the app; trust its X-Forwarded-* headers
ENV ASPNETCORE_FORWARDEDHEADERS_ENABLED=true
CMD ["/app/start.sh"]
