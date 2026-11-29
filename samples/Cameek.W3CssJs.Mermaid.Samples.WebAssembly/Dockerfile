FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src/samples
COPY . /src
RUN dotnet publish Cameek.W3CssJs.Mermaid.Samples.WebAssembly/Cameek.W3CssJs.Mermaid.Samples.WebAssembly.csproj \
    --configuration Release --output /publish

FROM docker.io/nginxinc/nginx-unprivileged:stable-alpine
COPY samples/Cameek.W3CssJs.Mermaid.Samples.WebAssembly/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /publish/wwwroot/ /usr/share/nginx/html/
USER 101:101
EXPOSE 8080
