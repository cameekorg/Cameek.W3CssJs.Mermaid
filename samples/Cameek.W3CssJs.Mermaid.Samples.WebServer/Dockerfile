FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src/samples
COPY . /src
RUN dotnet publish Cameek.W3CssJs.Mermaid.Samples.WebServer/Cameek.W3CssJs.Mermaid.Samples.WebServer.csproj \
    --configuration Release --output /publish -p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0
WORKDIR /app
COPY --from=build /publish/ ./
ENV ASPNETCORE_HTTP_PORTS=8080
USER $APP_UID
EXPOSE 8080
ENTRYPOINT ["dotnet", "Cameek.W3CssJs.Mermaid.Samples.WebServer.dll"]
