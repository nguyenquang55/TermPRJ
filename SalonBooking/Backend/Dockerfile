FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:10.0 AS build
ARG TARGETARCH
WORKDIR /src

COPY ["SalonBooking.Api.csproj", "./"]
RUN dotnet restore "SalonBooking.Api.csproj" -a "$TARGETARCH"

COPY . .
RUN dotnet publish "SalonBooking.Api.csproj" -c Release -a "$TARGETARCH" -o /app/publish --no-restore /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
ARG COMMIT_SHA=unknown
WORKDIR /app
ENV TZ=Asia/Ho_Chi_Minh
ENV ASPNETCORE_ENVIRONMENT=Production
ENV ASPNETCORE_URLS=http://0.0.0.0:8080
ENV APP_REVISION=${COMMIT_SHA}

COPY --from=build /app/publish .

EXPOSE 8080
ENTRYPOINT ["dotnet", "SalonBooking.Api.dll"]
