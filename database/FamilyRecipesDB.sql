IF DB_ID(N'FamilyRecipesDB') IS NULL CREATE DATABASE FamilyRecipesDB;
GO
USE FamilyRecipesDB;
GO
CREATE TABLE Categories (Id int IDENTITY PRIMARY KEY, Name nvarchar(80) NOT NULL UNIQUE);
CREATE TABLE Recipes (Id int IDENTITY PRIMARY KEY, Name nvarchar(160) NOT NULL, Description nvarchar(2000) NOT NULL DEFAULT N'', CategoryId int NOT NULL REFERENCES Categories(Id), CookMinutes int NOT NULL CHECK(CookMinutes>=0), Servings int NOT NULL CHECK(Servings>0), Difficulty nvarchar(30) NOT NULL, Notes nvarchar(4000) NOT NULL DEFAULT N'', PhotoPath nvarchar(500) NULL, CreatedAt datetime2 NOT NULL DEFAULT SYSUTCDATETIME());
CREATE TABLE Ingredients (Id int IDENTITY PRIMARY KEY, Name nvarchar(120) NOT NULL UNIQUE);
CREATE TABLE RecipeIngredients (RecipeId int NOT NULL REFERENCES Recipes(Id) ON DELETE CASCADE, IngredientId int NOT NULL REFERENCES Ingredients(Id), Quantity decimal(10,3) NOT NULL CHECK(Quantity>0), Unit nvarchar(30) NOT NULL, Note nvarchar(250) NOT NULL DEFAULT N'', CONSTRAINT PK_RecipeIngredients PRIMARY KEY(RecipeId,IngredientId));
CREATE TABLE RecipeSteps (Id int IDENTITY PRIMARY KEY, RecipeId int NOT NULL REFERENCES Recipes(Id) ON DELETE CASCADE, [Order] int NOT NULL, Instruction nvarchar(1500) NOT NULL, CONSTRAINT UQ_RecipeSteps_Order UNIQUE(RecipeId,[Order]));
CREATE TABLE ShoppingLists (Id int IDENTITY PRIMARY KEY, Name nvarchar(120) NOT NULL, CreatedAt datetime2 NOT NULL DEFAULT SYSUTCDATETIME());
CREATE TABLE ShoppingItems (Id int IDENTITY PRIMARY KEY, ShoppingListId int NOT NULL REFERENCES ShoppingLists(Id) ON DELETE CASCADE, ProductName nvarchar(120) NOT NULL, Quantity decimal(10,3) NOT NULL CHECK(Quantity>0), Unit nvarchar(30) NOT NULL, IsBought bit NOT NULL DEFAULT 0);
CREATE TABLE AppSettings ([Key] nvarchar(80) PRIMARY KEY, Value nvarchar(1000) NOT NULL);
CREATE INDEX IX_Recipes_Name ON Recipes(Name); CREATE INDEX IX_Recipes_CreatedAt ON Recipes(CreatedAt);
INSERT INTO Categories(Name) VALUES(N'Завтраки'),(N'Первые блюда'),(N'Вторые блюда'),(N'Салаты'),(N'Десерты'),(N'Выпечка'),(N'Напитки'),(N'Закуски');
