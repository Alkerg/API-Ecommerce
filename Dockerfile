# ---------- Compilación ----------
FROM mcr.microsoft.com/dotnet/sdk:8.0 AS build
WORKDIR /src

COPY APIEcommerce/APIEcommerce.csproj APIEcommerce/
RUN dotnet restore APIEcommerce/APIEcommerce.csproj

COPY APIEcommerce/ APIEcommerce/
RUN dotnet publish APIEcommerce/APIEcommerce.csproj -c Release -o /app/publish --no-restore /p:UseAppHost=false

# ---------- Ejecución ----------
FROM mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app

COPY --from=build /app/publish .

# La API guarda aquí las imágenes subidas y se ejecuta sin root
RUN mkdir -p wwwroot/ProductsImages && chown -R $APP_UID wwwroot/ProductsImages

ENV ASPNETCORE_ENVIRONMENT=Production \
    ASPNETCORE_HTTP_PORTS=8080
EXPOSE 8080

# Variables que se definen en el servidor al iniciar el contenedor.
#   ApiSettings__SecretKey
#   ConnectionStrings__PostgresConnection
#   SeedSettings__AdminEmail
#   SeedSettings__AdminPassword
#   SeedSettings__UserEmail
#   SeedSettings__UserPassword

USER $APP_UID
ENTRYPOINT ["dotnet", "APIEcommerce.dll"]
