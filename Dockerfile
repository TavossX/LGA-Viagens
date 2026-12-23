FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src
COPY NuGet.Config ./
COPY src ./src
RUN dotnet restore "src/TravelAgency.Api/TravelAgency.Api.csproj"
RUN dotnet publish "src/TravelAgency.Api/TravelAgency.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS final
WORKDIR /app
COPY --from=build /app/publish .
RUN mkdir -p /app/wwwroot/uploads/packages && chown -R app:app /app/wwwroot/uploads
ENV ASPNETCORE_URLS=http://+:8080
EXPOSE 8080
USER app
ENTRYPOINT ["dotnet", "TravelAgency.Api.dll"]
