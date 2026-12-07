FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src
COPY ["FamilyRecipes.Api/FamilyRecipes.Api.csproj", "FamilyRecipes.Api/"]
RUN dotnet restore "FamilyRecipes.Api/FamilyRecipes.Api.csproj"
COPY . .
WORKDIR "/src/FamilyRecipes.Api"
RUN dotnet build "FamilyRecipes.Api.csproj" -c Release -o /app/build

FROM build AS publish
RUN dotnet publish "FamilyRecipes.Api.csproj" -c Release -o /app/publish /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app
RUN apt-get update && apt-get install -y curl && rm -rf /var/lib/apt/lists/*
EXPOSE 80
EXPOSE 443
ENV ASPNETCORE_URLS=http://+:80
COPY --from=publish /app/publish .
ENTRYPOINT ["dotnet", "FamilyRecipes.Api.dll"]
