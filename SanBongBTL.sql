-- =============================================
-- PitchHub.vn - Full Database Setup Script
-- Chạy file này trong SQL Server Management Studio (SSMS)
-- hoặc sqlcmd để tạo database hoàn chỉnh
-- =============================================

USE master;
GO

IF DB_ID('SanBongBTL') IS NOT NULL
BEGIN
    ALTER DATABASE SanBongBTL SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE SanBongBTL;
END
GO

CREATE DATABASE SanBongBTL;
GO

USE SanBongBTL;
GO

-- =============================================
-- PHẦN 1: TẠO SCHEMA (Tables, Keys, Indexes)
-- =============================================
IF OBJECT_ID(N'[__EFMigrationsHistory]') IS NULL
BEGIN
    CREATE TABLE [__EFMigrationsHistory] (
        [MigrationId] nvarchar(150) NOT NULL,
        [ProductVersion] nvarchar(32) NOT NULL,
        CONSTRAINT [PK___EFMigrationsHistory] PRIMARY KEY ([MigrationId])
    );
END;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE TABLE [DichVus] (
        [Id] int NOT NULL IDENTITY,
        [TenDichVu] nvarchar(max) NOT NULL,
        [Gia] decimal(18,2) NOT NULL,
        [MoTa] nvarchar(max) NULL,
        CONSTRAINT [PK_DichVus] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE TABLE [Users] (
        [Id] int NOT NULL IDENTITY,
        [HoTen] nvarchar(max) NOT NULL,
        [Email] nvarchar(max) NOT NULL,
        [MatKhau] nvarchar(max) NOT NULL,
        [SoDienThoai] nvarchar(max) NULL,
        [VaiTro] nvarchar(max) NOT NULL,
        [NgayTao] datetime2 NOT NULL,
        CONSTRAINT [PK_Users] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE TABLE [SanBongs] (
        [Id] int NOT NULL IDENTITY,
        [TenSan] nvarchar(max) NOT NULL,
        [DiaChi] nvarchar(max) NOT NULL,
        [Quan] nvarchar(max) NOT NULL,
        [ThanhPho] nvarchar(max) NOT NULL,
        [LoaiSan] nvarchar(max) NOT NULL,
        [LoaiCo] nvarchar(max) NOT NULL,
        [HinhAnh] nvarchar(max) NULL,
        [MoTa] nvarchar(max) NOT NULL,
        [DanhGiaTrungBinh] float NOT NULL,
        [Latitude] float NOT NULL,
        [Longitude] float NOT NULL,
        [TrangThaiDuyet] nvarchar(max) NOT NULL,
        [OwnerId] int NOT NULL,
        CONSTRAINT [PK_SanBongs] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_SanBongs_Users_OwnerId] FOREIGN KEY ([OwnerId]) REFERENCES [Users] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE TABLE [DanhGias] (
        [Id] int NOT NULL IDENTITY,
        [SanBongId] int NOT NULL,
        [UserId] int NOT NULL,
        [SoSao] int NOT NULL,
        [NhanXet] nvarchar(max) NULL,
        [NgayDanhGia] datetime2 NOT NULL,
        CONSTRAINT [PK_DanhGias] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DanhGias_SanBongs_SanBongId] FOREIGN KEY ([SanBongId]) REFERENCES [SanBongs] ([Id]),
        CONSTRAINT [FK_DanhGias_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE TABLE [KhungGios] (
        [Id] int NOT NULL IDENTITY,
        [SanBongId] int NOT NULL,
        [GioBatDau] time NOT NULL,
        [GioKetThuc] time NOT NULL,
        [Gia] decimal(18,2) NOT NULL,
        [GiaGioVang] decimal(18,2) NOT NULL,
        [TrangThai] nvarchar(max) NOT NULL,
        [ThoiGianHetGiuCho] datetime2 NULL,
        CONSTRAINT [PK_KhungGios] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_KhungGios_SanBongs_SanBongId] FOREIGN KEY ([SanBongId]) REFERENCES [SanBongs] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE TABLE [DatSans] (
        [Id] int NOT NULL IDENTITY,
        [UserId] int NOT NULL,
        [KhungGioId] int NOT NULL,
        [NgayThiDau] datetime2 NOT NULL,
        [TienCoc] decimal(18,2) NOT NULL,
        [MaXacNhan] nvarchar(max) NOT NULL,
        [TrangThai] nvarchar(max) NOT NULL,
        [ThoiGianTao] datetime2 NOT NULL,
        CONSTRAINT [PK_DatSans] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DatSans_KhungGios_KhungGioId] FOREIGN KEY ([KhungGioId]) REFERENCES [KhungGios] ([Id]),
        CONSTRAINT [FK_DatSans_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE TABLE [DatSan_DichVus] (
        [Id] int NOT NULL IDENTITY,
        [DatSanId] int NOT NULL,
        [DichVuId] int NOT NULL,
        [SoLuong] int NOT NULL,
        CONSTRAINT [PK_DatSan_DichVus] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DatSan_DichVus_DatSans_DatSanId] FOREIGN KEY ([DatSanId]) REFERENCES [DatSans] ([Id]),
        CONSTRAINT [FK_DatSan_DichVus_DichVus_DichVuId] FOREIGN KEY ([DichVuId]) REFERENCES [DichVus] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE TABLE [Matchmakings] (
        [Id] int NOT NULL IDENTITY,
        [DatSanId] int NOT NULL,
        [UserId] int NOT NULL,
        [TieuDe] nvarchar(max) NOT NULL,
        [MoTa] nvarchar(max) NULL,
        [SoNguoiCanThem] int NOT NULL,
        [TrangThai] nvarchar(max) NOT NULL,
        [NgayDang] datetime2 NOT NULL,
        CONSTRAINT [PK_Matchmakings] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_Matchmakings_DatSans_DatSanId] FOREIGN KEY ([DatSanId]) REFERENCES [DatSans] ([Id]),
        CONSTRAINT [FK_Matchmakings_Users_UserId] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_DanhGias_SanBongId] ON [DanhGias] ([SanBongId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_DanhGias_UserId] ON [DanhGias] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_DatSan_DichVus_DatSanId] ON [DatSan_DichVus] ([DatSanId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_DatSan_DichVus_DichVuId] ON [DatSan_DichVus] ([DichVuId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_DatSans_KhungGioId] ON [DatSans] ([KhungGioId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_DatSans_UserId] ON [DatSans] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_KhungGios_SanBongId] ON [KhungGios] ([SanBongId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE UNIQUE INDEX [IX_Matchmakings_DatSanId] ON [Matchmakings] ([DatSanId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_Matchmakings_UserId] ON [Matchmakings] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    CREATE INDEX [IX_SanBongs_OwnerId] ON [SanBongs] ([OwnerId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260410092038_InitialCreate'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260410092038_InitialCreate', N'8.0.25');
END;
GO

COMMIT;
GO

BEGIN TRANSACTION;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DanhGias] DROP CONSTRAINT [FK_DanhGias_SanBongs_SanBongId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DanhGias] DROP CONSTRAINT [FK_DanhGias_Users_UserId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSan_DichVus] DROP CONSTRAINT [FK_DatSan_DichVus_DatSans_DatSanId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSan_DichVus] DROP CONSTRAINT [FK_DatSan_DichVus_DichVus_DichVuId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] DROP CONSTRAINT [FK_DatSans_KhungGios_KhungGioId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] DROP CONSTRAINT [FK_DatSans_Users_UserId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [KhungGios] DROP CONSTRAINT [FK_KhungGios_SanBongs_SanBongId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Matchmakings] DROP CONSTRAINT [FK_Matchmakings_DatSans_DatSanId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Matchmakings] DROP CONSTRAINT [FK_Matchmakings_Users_UserId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] DROP CONSTRAINT [FK_SanBongs_Users_OwnerId];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Users] DROP CONSTRAINT [PK_Users];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] DROP CONSTRAINT [PK_SanBongs];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Matchmakings] DROP CONSTRAINT [PK_Matchmakings];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [KhungGios] DROP CONSTRAINT [PK_KhungGios];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DichVus] DROP CONSTRAINT [PK_DichVus];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] DROP CONSTRAINT [PK_DatSans];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSan_DichVus] DROP CONSTRAINT [PK_DatSan_DichVus];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DanhGias] DROP CONSTRAINT [PK_DanhGias];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DROP INDEX [IX_DanhGias_UserId] ON [DanhGias];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    EXEC sp_rename N'[Matchmakings].[IX_Matchmakings_DatSanId]', N'UQ__Matchmak__AE3C65EBA19D6212', N'INDEX';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var0 sysname;
    SELECT @var0 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Users]') AND [c].[name] = N'VaiTro');
    IF @var0 IS NOT NULL EXEC(N'ALTER TABLE [Users] DROP CONSTRAINT [' + @var0 + '];');
    ALTER TABLE [Users] ALTER COLUMN [VaiTro] nvarchar(20) NOT NULL;
    ALTER TABLE [Users] ADD DEFAULT N'User' FOR [VaiTro];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var1 sysname;
    SELECT @var1 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Users]') AND [c].[name] = N'SoDienThoai');
    IF @var1 IS NOT NULL EXEC(N'ALTER TABLE [Users] DROP CONSTRAINT [' + @var1 + '];');
    ALTER TABLE [Users] ALTER COLUMN [SoDienThoai] nvarchar(20) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var2 sysname;
    SELECT @var2 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Users]') AND [c].[name] = N'NgayTao');
    IF @var2 IS NOT NULL EXEC(N'ALTER TABLE [Users] DROP CONSTRAINT [' + @var2 + '];');
    ALTER TABLE [Users] ALTER COLUMN [NgayTao] datetime NOT NULL;
    ALTER TABLE [Users] ADD DEFAULT ((getdate())) FOR [NgayTao];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var3 sysname;
    SELECT @var3 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Users]') AND [c].[name] = N'MatKhau');
    IF @var3 IS NOT NULL EXEC(N'ALTER TABLE [Users] DROP CONSTRAINT [' + @var3 + '];');
    ALTER TABLE [Users] ALTER COLUMN [MatKhau] nvarchar(255) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var4 sysname;
    SELECT @var4 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Users]') AND [c].[name] = N'HoTen');
    IF @var4 IS NOT NULL EXEC(N'ALTER TABLE [Users] DROP CONSTRAINT [' + @var4 + '];');
    ALTER TABLE [Users] ALTER COLUMN [HoTen] nvarchar(100) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var5 sysname;
    SELECT @var5 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Users]') AND [c].[name] = N'Email');
    IF @var5 IS NOT NULL EXEC(N'ALTER TABLE [Users] DROP CONSTRAINT [' + @var5 + '];');
    ALTER TABLE [Users] ALTER COLUMN [Email] nvarchar(150) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Users] ADD [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Users] ADD [OwnerIdCuaStaff] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var6 sysname;
    SELECT @var6 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'TrangThaiDuyet');
    IF @var6 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var6 + '];');
    ALTER TABLE [SanBongs] ALTER COLUMN [TrangThaiDuyet] nvarchar(20) NOT NULL;
    ALTER TABLE [SanBongs] ADD DEFAULT N'ChoDuyet' FOR [TrangThaiDuyet];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var7 sysname;
    SELECT @var7 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'ThanhPho');
    IF @var7 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var7 + '];');
    ALTER TABLE [SanBongs] ALTER COLUMN [ThanhPho] nvarchar(100) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var8 sysname;
    SELECT @var8 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'TenSan');
    IF @var8 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var8 + '];');
    ALTER TABLE [SanBongs] ALTER COLUMN [TenSan] nvarchar(200) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var9 sysname;
    SELECT @var9 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'Quan');
    IF @var9 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var9 + '];');
    ALTER TABLE [SanBongs] ALTER COLUMN [Quan] nvarchar(100) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var10 sysname;
    SELECT @var10 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'MoTa');
    IF @var10 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var10 + '];');
    ALTER TABLE [SanBongs] ADD DEFAULT N'' FOR [MoTa];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var11 sysname;
    SELECT @var11 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'LoaiSan');
    IF @var11 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var11 + '];');
    ALTER TABLE [SanBongs] ALTER COLUMN [LoaiSan] nvarchar(5) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var12 sysname;
    SELECT @var12 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'LoaiCo');
    IF @var12 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var12 + '];');
    ALTER TABLE [SanBongs] ALTER COLUMN [LoaiCo] nvarchar(50) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var13 sysname;
    SELECT @var13 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'HinhAnh');
    IF @var13 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var13 + '];');
    ALTER TABLE [SanBongs] ALTER COLUMN [HinhAnh] nvarchar(500) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var14 sysname;
    SELECT @var14 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[SanBongs]') AND [c].[name] = N'DiaChi');
    IF @var14 IS NOT NULL EXEC(N'ALTER TABLE [SanBongs] DROP CONSTRAINT [' + @var14 + '];');
    ALTER TABLE [SanBongs] ALTER COLUMN [DiaChi] nvarchar(300) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] ADD [DaKyHopDong] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] ADD [IsHidden] bit NOT NULL DEFAULT CAST(0 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] ADD [NgayKyHopDong] datetime NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] ADD [NoiDungHopDong] nvarchar(max) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] ADD [TyLeCoc] decimal(3,2) NOT NULL DEFAULT 0.3;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var15 sysname;
    SELECT @var15 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Matchmakings]') AND [c].[name] = N'TrangThai');
    IF @var15 IS NOT NULL EXEC(N'ALTER TABLE [Matchmakings] DROP CONSTRAINT [' + @var15 + '];');
    ALTER TABLE [Matchmakings] ALTER COLUMN [TrangThai] nvarchar(20) NOT NULL;
    ALTER TABLE [Matchmakings] ADD DEFAULT N'DangTim' FOR [TrangThai];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var16 sysname;
    SELECT @var16 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Matchmakings]') AND [c].[name] = N'TieuDe');
    IF @var16 IS NOT NULL EXEC(N'ALTER TABLE [Matchmakings] DROP CONSTRAINT [' + @var16 + '];');
    ALTER TABLE [Matchmakings] ALTER COLUMN [TieuDe] nvarchar(200) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var17 sysname;
    SELECT @var17 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Matchmakings]') AND [c].[name] = N'SoNguoiCanThem');
    IF @var17 IS NOT NULL EXEC(N'ALTER TABLE [Matchmakings] DROP CONSTRAINT [' + @var17 + '];');
    ALTER TABLE [Matchmakings] ADD DEFAULT 1 FOR [SoNguoiCanThem];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var18 sysname;
    SELECT @var18 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Matchmakings]') AND [c].[name] = N'NgayDang');
    IF @var18 IS NOT NULL EXEC(N'ALTER TABLE [Matchmakings] DROP CONSTRAINT [' + @var18 + '];');
    ALTER TABLE [Matchmakings] ALTER COLUMN [NgayDang] datetime NOT NULL;
    ALTER TABLE [Matchmakings] ADD DEFAULT ((getdate())) FOR [NgayDang];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var19 sysname;
    SELECT @var19 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[Matchmakings]') AND [c].[name] = N'MoTa');
    IF @var19 IS NOT NULL EXEC(N'ALTER TABLE [Matchmakings] DROP CONSTRAINT [' + @var19 + '];');
    ALTER TABLE [Matchmakings] ALTER COLUMN [MoTa] nvarchar(1000) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var20 sysname;
    SELECT @var20 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[KhungGios]') AND [c].[name] = N'TrangThai');
    IF @var20 IS NOT NULL EXEC(N'ALTER TABLE [KhungGios] DROP CONSTRAINT [' + @var20 + '];');
    ALTER TABLE [KhungGios] ALTER COLUMN [TrangThai] nvarchar(20) NOT NULL;
    ALTER TABLE [KhungGios] ADD DEFAULT N'Trong' FOR [TrangThai];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var21 sysname;
    SELECT @var21 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[KhungGios]') AND [c].[name] = N'ThoiGianHetGiuCho');
    IF @var21 IS NOT NULL EXEC(N'ALTER TABLE [KhungGios] DROP CONSTRAINT [' + @var21 + '];');
    ALTER TABLE [KhungGios] ALTER COLUMN [ThoiGianHetGiuCho] datetime NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [KhungGios] ADD [GiaCuoiTuan] decimal(18,2) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [KhungGios] ADD [LoaiNgay] nvarchar(20) NOT NULL DEFAULT N'TatCa';
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var22 sysname;
    SELECT @var22 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DichVus]') AND [c].[name] = N'TenDichVu');
    IF @var22 IS NOT NULL EXEC(N'ALTER TABLE [DichVus] DROP CONSTRAINT [' + @var22 + '];');
    ALTER TABLE [DichVus] ALTER COLUMN [TenDichVu] nvarchar(100) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var23 sysname;
    SELECT @var23 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DichVus]') AND [c].[name] = N'MoTa');
    IF @var23 IS NOT NULL EXEC(N'ALTER TABLE [DichVus] DROP CONSTRAINT [' + @var23 + '];');
    ALTER TABLE [DichVus] ALTER COLUMN [MoTa] nvarchar(500) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DichVus] ADD [DanhMucDichVuId] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DichVus] ADD [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DichVus] ADD [SanBongId] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DichVus] ADD [TonKho] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var24 sysname;
    SELECT @var24 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DatSans]') AND [c].[name] = N'TrangThai');
    IF @var24 IS NOT NULL EXEC(N'ALTER TABLE [DatSans] DROP CONSTRAINT [' + @var24 + '];');
    ALTER TABLE [DatSans] ALTER COLUMN [TrangThai] nvarchar(20) NOT NULL;
    ALTER TABLE [DatSans] ADD DEFAULT N'ChoDuyet' FOR [TrangThai];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var25 sysname;
    SELECT @var25 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DatSans]') AND [c].[name] = N'ThoiGianTao');
    IF @var25 IS NOT NULL EXEC(N'ALTER TABLE [DatSans] DROP CONSTRAINT [' + @var25 + '];');
    ALTER TABLE [DatSans] ALTER COLUMN [ThoiGianTao] datetime NOT NULL;
    ALTER TABLE [DatSans] ADD DEFAULT ((getdate())) FOR [ThoiGianTao];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var26 sysname;
    SELECT @var26 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DatSans]') AND [c].[name] = N'NgayThiDau');
    IF @var26 IS NOT NULL EXEC(N'ALTER TABLE [DatSans] DROP CONSTRAINT [' + @var26 + '];');
    ALTER TABLE [DatSans] ALTER COLUMN [NgayThiDau] datetime NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var27 sysname;
    SELECT @var27 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DatSans]') AND [c].[name] = N'MaXacNhan');
    IF @var27 IS NOT NULL EXEC(N'ALTER TABLE [DatSans] DROP CONSTRAINT [' + @var27 + '];');
    ALTER TABLE [DatSans] ALTER COLUMN [MaXacNhan] nvarchar(50) NOT NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD [GhiChuSuCo] nvarchar(500) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD [LoaiSuCo] nvarchar(20) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD [StaffCheckInId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD [StaffCheckOutId] int NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD [TongTien] decimal(18,2) NOT NULL DEFAULT 0.0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var28 sysname;
    SELECT @var28 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DatSan_DichVus]') AND [c].[name] = N'SoLuong');
    IF @var28 IS NOT NULL EXEC(N'ALTER TABLE [DatSan_DichVus] DROP CONSTRAINT [' + @var28 + '];');
    ALTER TABLE [DatSan_DichVus] ADD DEFAULT 1 FOR [SoLuong];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var29 sysname;
    SELECT @var29 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DanhGias]') AND [c].[name] = N'SoSao');
    IF @var29 IS NOT NULL EXEC(N'ALTER TABLE [DanhGias] DROP CONSTRAINT [' + @var29 + '];');
    ALTER TABLE [DanhGias] ADD DEFAULT 5 FOR [SoSao];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var30 sysname;
    SELECT @var30 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DanhGias]') AND [c].[name] = N'NhanXet');
    IF @var30 IS NOT NULL EXEC(N'ALTER TABLE [DanhGias] DROP CONSTRAINT [' + @var30 + '];');
    ALTER TABLE [DanhGias] ALTER COLUMN [NhanXet] nvarchar(1000) NULL;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    DECLARE @var31 sysname;
    SELECT @var31 = [d].[name]
    FROM [sys].[default_constraints] [d]
    INNER JOIN [sys].[columns] [c] ON [d].[parent_column_id] = [c].[column_id] AND [d].[parent_object_id] = [c].[object_id]
    WHERE ([d].[parent_object_id] = OBJECT_ID(N'[DanhGias]') AND [c].[name] = N'NgayDanhGia');
    IF @var31 IS NOT NULL EXEC(N'ALTER TABLE [DanhGias] DROP CONSTRAINT [' + @var31 + '];');
    ALTER TABLE [DanhGias] ALTER COLUMN [NgayDanhGia] datetime NOT NULL;
    ALTER TABLE [DanhGias] ADD DEFAULT ((getdate())) FOR [NgayDanhGia];
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DanhGias] ADD [DatSanId] int NOT NULL DEFAULT 0;
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Users] ADD CONSTRAINT [PK__Users__3214EC0731B6ED02] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] ADD CONSTRAINT [PK__SanBongs__3214EC07B553D465] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Matchmakings] ADD CONSTRAINT [PK__Matchmak__3214EC07934708EB] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [KhungGios] ADD CONSTRAINT [PK__KhungGio__3214EC07BBE9DFC3] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DichVus] ADD CONSTRAINT [PK__DichVus__3214EC0794085133] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD CONSTRAINT [PK__DatSans__3214EC07965DF6D4] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSan_DichVus] ADD CONSTRAINT [PK__DatSan_D__3214EC07CF8773E8] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DanhGias] ADD CONSTRAINT [PK__DanhGias__3214EC07D929FE0E] PRIMARY KEY ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE TABLE [AuditLogs] (
        [Id] int NOT NULL IDENTITY,
        [UserId] int NOT NULL,
        [VaiTro] nvarchar(20) NOT NULL,
        [HanhDong] nvarchar(100) NOT NULL,
        [DoiTuong] nvarchar(50) NOT NULL,
        [DoiTuongId] int NOT NULL,
        [MoTa] nvarchar(500) NULL,
        [IpAddress] nvarchar(50) NULL,
        [ThoiGian] datetime NOT NULL DEFAULT ((getdate())),
        CONSTRAINT [PK__AuditLog__3214EC07B98758BC] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_AuditLogs_User] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE TABLE [DanhMucDichVu] (
        [Id] int NOT NULL IDENTITY,
        [TenDichVu] nvarchar(100) NOT NULL,
        [Icon] nvarchar(10) NULL,
        [MoTa] nvarchar(500) NULL,
        [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
        CONSTRAINT [PK__DanhMucD__3214EC074DA53941] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE TABLE [DanhMucLoaiCo] (
        [Id] int NOT NULL IDENTITY,
        [MaLoai] nvarchar(20) NOT NULL,
        [TenLoai] nvarchar(100) NOT NULL,
        [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
        CONSTRAINT [PK__DanhMucL__3214EC078B9DADB2] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE TABLE [DanhMucLoaiSan] (
        [Id] int NOT NULL IDENTITY,
        [MaLoai] nvarchar(5) NOT NULL,
        [TenLoai] nvarchar(50) NOT NULL,
        [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
        CONSTRAINT [PK__DanhMucL__3214EC0729420409] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE TABLE [KhieuNais] (
        [Id] int NOT NULL IDENTITY,
        [DatSanId] int NOT NULL,
        [UserId] int NOT NULL,
        [LyDo] nvarchar(1000) NOT NULL,
        [TrangThai] nvarchar(20) NOT NULL DEFAULT N'ChoXuLy',
        [GhiChuAdmin] nvarchar(500) NULL,
        [SoTienHoan] decimal(18,2) NULL,
        [NgayGui] datetime NOT NULL DEFAULT ((getdate())),
        [NgayXuLy] datetime NULL,
        [AdminXuLyId] int NULL,
        CONSTRAINT [PK__KhieuNai__3214EC07331207BC] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_KhieuNais_Admin] FOREIGN KEY ([AdminXuLyId]) REFERENCES [Users] ([Id]),
        CONSTRAINT [FK_KhieuNais_DatSan] FOREIGN KEY ([DatSanId]) REFERENCES [DatSans] ([Id]),
        CONSTRAINT [FK_KhieuNais_User] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE TABLE [StaffSanPhanCong] (
        [Id] int NOT NULL IDENTITY,
        [StaffId] int NOT NULL,
        [SanBongId] int NOT NULL,
        [NgayGan] datetime NOT NULL DEFAULT ((getdate())),
        CONSTRAINT [PK__StaffSan__3214EC07A46AE590] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_StaffSan_SanBong] FOREIGN KEY ([SanBongId]) REFERENCES [SanBongs] ([Id]),
        CONSTRAINT [FK_StaffSan_Staff] FOREIGN KEY ([StaffId]) REFERENCES [Users] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE TABLE [VungKhuVucs] (
        [Id] int NOT NULL IDENTITY,
        [TenVung] nvarchar(100) NOT NULL,
        [MoTa] nvarchar(300) NULL,
        [TyLeHoaHong] decimal(3,2) NOT NULL DEFAULT 0.1,
        [MauSac] nvarchar(10) NOT NULL DEFAULT N'#1ed760',
        [Lat] float NOT NULL DEFAULT 21.028500000000001E0,
        [Lng] float NOT NULL DEFAULT 105.85420000000001E0,
        [DefaultZoom] int NOT NULL DEFAULT 12,
        [ThuTu] int NOT NULL,
        [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
        CONSTRAINT [PK__VungKhuV__3214EC07658D9681] PRIMARY KEY ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE TABLE [DanhMucQuan] (
        [Id] int NOT NULL IDENTITY,
        [TenQuan] nvarchar(100) NOT NULL,
        [ThanhPho] nvarchar(100) NOT NULL DEFAULT N'Hà Nội',
        [ThuTu] int NOT NULL,
        [IsActive] bit NOT NULL DEFAULT CAST(1 AS bit),
        [VungKhuVucId] int NULL,
        CONSTRAINT [PK__DanhMucQ__3214EC0729878EAD] PRIMARY KEY ([Id]),
        CONSTRAINT [FK_DanhMucQuan_Vung] FOREIGN KEY ([VungKhuVucId]) REFERENCES [VungKhuVucs] ([Id])
    );
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_Users_OwnerIdCuaStaff] ON [Users] ([OwnerIdCuaStaff]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_Users_VaiTro] ON [Users] ([VaiTro]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE UNIQUE INDEX [UQ__Users__A9D10534A9983397] ON [Users] ([Email]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_SanBongs_IsHidden] ON [SanBongs] ([IsHidden]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_SanBongs_Quan] ON [SanBongs] ([Quan]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_SanBongs_TrangThai] ON [SanBongs] ([TrangThaiDuyet]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_Matchmakings_TrangThai] ON [Matchmakings] ([TrangThai]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_KhungGios_LoaiNgay] ON [KhungGios] ([LoaiNgay]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_KhungGios_TrangThai] ON [KhungGios] ([TrangThai]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_DichVus_DanhMucDichVuId] ON [DichVus] ([DanhMucDichVuId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_DichVus_SanBongId] ON [DichVus] ([SanBongId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_DatSans_NgayThiDau] ON [DatSans] ([NgayThiDau]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_DatSans_StaffCheckIn] ON [DatSans] ([StaffCheckInId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_DatSans_StaffCheckOutId] ON [DatSans] ([StaffCheckOutId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_DatSans_TrangThai] ON [DatSans] ([TrangThai]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE UNIQUE INDEX [UQ__DatSans__02DF438457E964F2] ON [DatSans] ([MaXacNhan]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_DanhGias_DatSanId] ON [DanhGias] ([DatSanId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE UNIQUE INDEX [UQ_DanhGia_User_DatSan] ON [DanhGias] ([UserId], [DatSanId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_AuditLogs_HanhDong] ON [AuditLogs] ([HanhDong]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_AuditLogs_ThoiGian] ON [AuditLogs] ([ThoiGian]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_AuditLogs_UserId] ON [AuditLogs] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE UNIQUE INDEX [UQ__DanhMucL__730A5758B292C788] ON [DanhMucLoaiCo] ([MaLoai]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE UNIQUE INDEX [UQ__DanhMucL__730A5758D447AFF2] ON [DanhMucLoaiSan] ([MaLoai]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_DanhMucQuan_VungKhuVucId] ON [DanhMucQuan] ([VungKhuVucId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE UNIQUE INDEX [UQ__DanhMucQ__73528DBBAC1BD689] ON [DanhMucQuan] ([TenQuan]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_KhieuNais_AdminXuLyId] ON [KhieuNais] ([AdminXuLyId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_KhieuNais_DatSanId] ON [KhieuNais] ([DatSanId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_KhieuNais_TrangThai] ON [KhieuNais] ([TrangThai]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_KhieuNais_UserId] ON [KhieuNais] ([UserId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_StaffSan_SanBongId] ON [StaffSanPhanCong] ([SanBongId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE INDEX [IX_StaffSan_StaffId] ON [StaffSanPhanCong] ([StaffId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE UNIQUE INDEX [UQ_StaffSan] ON [StaffSanPhanCong] ([StaffId], [SanBongId]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    CREATE UNIQUE INDEX [UQ__VungKhuV__D64F707F63384C9C] ON [VungKhuVucs] ([TenVung]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DanhGias] ADD CONSTRAINT [FK_DanhGias_DatSan] FOREIGN KEY ([DatSanId]) REFERENCES [DatSans] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DanhGias] ADD CONSTRAINT [FK_DanhGias_SanBong] FOREIGN KEY ([SanBongId]) REFERENCES [SanBongs] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DanhGias] ADD CONSTRAINT [FK_DanhGias_User] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSan_DichVus] ADD CONSTRAINT [FK_DatSanDichVu_DatSan] FOREIGN KEY ([DatSanId]) REFERENCES [DatSans] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSan_DichVus] ADD CONSTRAINT [FK_DatSanDichVu_DichVu] FOREIGN KEY ([DichVuId]) REFERENCES [DichVus] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD CONSTRAINT [FK_DatSans_KhungGio] FOREIGN KEY ([KhungGioId]) REFERENCES [KhungGios] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD CONSTRAINT [FK_DatSans_StaffCheckIn] FOREIGN KEY ([StaffCheckInId]) REFERENCES [Users] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD CONSTRAINT [FK_DatSans_StaffCheckOut] FOREIGN KEY ([StaffCheckOutId]) REFERENCES [Users] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DatSans] ADD CONSTRAINT [FK_DatSans_User] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DichVus] ADD CONSTRAINT [FK_DichVus_DanhMuc] FOREIGN KEY ([DanhMucDichVuId]) REFERENCES [DanhMucDichVu] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [DichVus] ADD CONSTRAINT [FK_DichVus_SanBong] FOREIGN KEY ([SanBongId]) REFERENCES [SanBongs] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [KhungGios] ADD CONSTRAINT [FK_KhungGios_SanBong] FOREIGN KEY ([SanBongId]) REFERENCES [SanBongs] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Matchmakings] ADD CONSTRAINT [FK_Matchmakings_DatSan] FOREIGN KEY ([DatSanId]) REFERENCES [DatSans] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Matchmakings] ADD CONSTRAINT [FK_Matchmakings_User] FOREIGN KEY ([UserId]) REFERENCES [Users] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [SanBongs] ADD CONSTRAINT [FK_SanBongs_Owner] FOREIGN KEY ([OwnerId]) REFERENCES [Users] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    ALTER TABLE [Users] ADD CONSTRAINT [FK_Users_OwnerCuaStaff] FOREIGN KEY ([OwnerIdCuaStaff]) REFERENCES [Users] ([Id]);
END;
GO

IF NOT EXISTS (
    SELECT * FROM [__EFMigrationsHistory]
    WHERE [MigrationId] = N'20260513023037_AddMissingTables'
)
BEGIN
    INSERT INTO [__EFMigrationsHistory] ([MigrationId], [ProductVersion])
    VALUES (N'20260513023037_AddMissingTables', N'8.0.25');
END;
GO

COMMIT;
GO



-- =============================================
-- PHẦN 2: DỮ LIỆU MẪU
-- =============================================

USE SanBongBTL;
GO
SET IDENTITY_INSERT ON -- handled per table

-- DanhMucQuan (8 rows)
SET IDENTITY_INSERT [DanhMucQuan] ON;
INSERT INTO [DanhMucQuan] ([Id], [TenQuan], [ThanhPho], [ThuTu], [IsActive], [VungKhuVucId]) VALUES (N'1', N'Cầu Giấy', N'Hà Nội', N'1', N'1', N'1');
INSERT INTO [DanhMucQuan] ([Id], [TenQuan], [ThanhPho], [ThuTu], [IsActive], [VungKhuVucId]) VALUES (N'2', N'Đống Đa', N'Hà Nội', N'2', N'1', N'1');
INSERT INTO [DanhMucQuan] ([Id], [TenQuan], [ThanhPho], [ThuTu], [IsActive], [VungKhuVucId]) VALUES (N'3', N'Hoàng Mai', N'Hà Nội', N'3', N'1', N'1');
INSERT INTO [DanhMucQuan] ([Id], [TenQuan], [ThanhPho], [ThuTu], [IsActive], [VungKhuVucId]) VALUES (N'4', N'Long Biên', N'Hà Nội', N'4', N'1', N'1');
INSERT INTO [DanhMucQuan] ([Id], [TenQuan], [ThanhPho], [ThuTu], [IsActive], [VungKhuVucId]) VALUES (N'5', N'Nam Từ Liêm', N'Hà Nội', N'5', N'1', N'2');
INSERT INTO [DanhMucQuan] ([Id], [TenQuan], [ThanhPho], [ThuTu], [IsActive], [VungKhuVucId]) VALUES (N'6', N'Bắc Từ Liêm', N'Hà Nội', N'6', N'1', N'2');
INSERT INTO [DanhMucQuan] ([Id], [TenQuan], [ThanhPho], [ThuTu], [IsActive], [VungKhuVucId]) VALUES (N'7', N'Hai Bà Trưng', N'Hà Nội', N'7', N'1', N'1');
INSERT INTO [DanhMucQuan] ([Id], [TenQuan], [ThanhPho], [ThuTu], [IsActive], [VungKhuVucId]) VALUES (N'8', N'Thanh Xuân', N'Hà Nội', N'8', N'1', N'1');
SET IDENTITY_INSERT [DanhMucQuan] OFF;

-- DanhMucLoaiSan (3 rows)
SET IDENTITY_INSERT [DanhMucLoaiSan] ON;
INSERT INTO [DanhMucLoaiSan] ([Id], [MaLoai], [TenLoai], [IsActive]) VALUES (N'4', N'5', N'Sân 5 người', N'1');
INSERT INTO [DanhMucLoaiSan] ([Id], [MaLoai], [TenLoai], [IsActive]) VALUES (N'5', N'7', N'Sân 7 người', N'1');
INSERT INTO [DanhMucLoaiSan] ([Id], [MaLoai], [TenLoai], [IsActive]) VALUES (N'6', N'11', N'Sân 11 người', N'1');
SET IDENTITY_INSERT [DanhMucLoaiSan] OFF;

-- DanhMucLoaiCo (2 rows)
SET IDENTITY_INSERT [DanhMucLoaiCo] ON;
INSERT INTO [DanhMucLoaiCo] ([Id], [MaLoai], [TenLoai], [IsActive]) VALUES (N'3', N'Nhan tao', N'Cỏ nhân tạo', N'1');
INSERT INTO [DanhMucLoaiCo] ([Id], [MaLoai], [TenLoai], [IsActive]) VALUES (N'4', N'Tu nhien', N'Cỏ tự nhiên', N'1');
SET IDENTITY_INSERT [DanhMucLoaiCo] OFF;

-- DanhMucDichVu (4 rows)
SET IDENTITY_INSERT [DanhMucDichVu] ON;
INSERT INTO [DanhMucDichVu] ([Id], [TenDichVu], [Icon], [MoTa], [IsActive]) VALUES (N'5', N'Nước uống', N'??', N'Nước lọc/nước ngọt', N'1');
INSERT INTO [DanhMucDichVu] ([Id], [TenDichVu], [Icon], [MoTa], [IsActive]) VALUES (N'6', N'Thuê bóng', N'?', N'Bóng thi đấu Size 4/5', N'1');
INSERT INTO [DanhMucDichVu] ([Id], [TenDichVu], [Icon], [MoTa], [IsActive]) VALUES (N'7', N'Thuê trọng tài', N'??', N'Trọng tài kinh nghiệm', N'1');
INSERT INTO [DanhMucDichVu] ([Id], [TenDichVu], [Icon], [MoTa], [IsActive]) VALUES (N'8', N'Thuê áo đấu', N'??', N'Áo đấu có số', N'1');
SET IDENTITY_INSERT [DanhMucDichVu] OFF;

-- Users (5 rows)
SET IDENTITY_INSERT [Users] ON;
INSERT INTO [Users] ([Id], [HoTen], [Email], [MatKhau], [SoDienThoai], [VaiTro], [NgayTao], [IsActive], [OwnerIdCuaStaff]) VALUES (N'1', N'Admin PitchHub', N'admin@pitchhub.vn', N'$2a$11$2BwLGhTf24579oKLWs0jD.uTo/n9hNaSU5nXrEfcSrmbhMGHUEF1S', N'0901000001', N'Admin', N'May 13 2026 10:09AM', N'1', NULL);
INSERT INTO [Users] ([Id], [HoTen], [Email], [MatKhau], [SoDienThoai], [VaiTro], [NgayTao], [IsActive], [OwnerIdCuaStaff]) VALUES (N'2', N'Vũ Nguyễn Tuấn Kiệt', N'owner1@gmail.com', N'$2a$11$fm7Y1.fb2H3R/PIEvLE/Tuv/05HjXAWR4V74.Kufbe8fnM5jmhsCG', N'0901000002', N'Owner', N'May 13 2026 10:09AM', N'1', NULL);
INSERT INTO [Users] ([Id], [HoTen], [Email], [MatKhau], [SoDienThoai], [VaiTro], [NgayTao], [IsActive], [OwnerIdCuaStaff]) VALUES (N'3', N'Nguyễn Công Nam', N'user1@gmail.com', N'$2a$11$3iwHUGt4hv4YywZcmDycb.p6wk3GDLt1RmwwYVORtkvdQSTju97s6', N'0901000003', N'User', N'May 13 2026 10:09AM', N'1', NULL);
INSERT INTO [Users] ([Id], [HoTen], [Email], [MatKhau], [SoDienThoai], [VaiTro], [NgayTao], [IsActive], [OwnerIdCuaStaff]) VALUES (N'4', N'Đào Việt Toàn', N'staff@pitchhub.vn', N'$2a$11$St9.Zhc/1u.4WSITJhDRlO1/WWJHVD711u95B3OjSOiqK47cM.Y9O', N'0901000004', N'Staff', N'May 13 2026 10:09AM', N'1', N'2');
INSERT INTO [Users] ([Id], [HoTen], [Email], [MatKhau], [SoDienThoai], [VaiTro], [NgayTao], [IsActive], [OwnerIdCuaStaff]) VALUES (N'6', N'Đ T', N'viettoan2003kim@gmail.com', N'$2a$11$UAh4ZW7ut.p77rCLdfS3GOssohEY0SkISXpOoHiH25oEu5zIMPnr6', N'0961239629', N'User', N'May 13 2026  3:52PM', N'1', NULL);
SET IDENTITY_INSERT [Users] OFF;

-- SanBongs (13 rows)
SET IDENTITY_INSERT [SanBongs] ON;
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'1', N'Sân Cầu Giấy Sport', N'12 Xuân Thủy', N'Cầu Giấy', N'Hà Nội', N'5', N'Nhan tao', NULL, N'Sân cỏ nhân tạo chất lượng cao, đèn chiếu sáng.', N'5', N'21.0362', N'105.783', N'DaDuyet', N'2', N'1', N'0', NULL, NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'2', N'Sân Đống Đa Arena', N'45 Tây Sơn', N'Đống Đa', N'Hà Nội', N'7', N'Nhan tao', NULL, N'Sân 7 người rộng rãi, có mái che.', N'4.2', N'21.0198', N'105.841', N'DaDuyet', N'2', N'1', N'0', NULL, NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'3', N'Sân Hoàng Mai FC', N'78 Giải Phóng', N'Hoàng Mai', N'Hà Nội', N'5', N'Tu nhien', NULL, N'Sân cỏ tự nhiên thoáng mát.', N'3.8', N'20.9876', N'105.854', N'DaDuyet', N'2', N'1', N'0', NULL, NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'4', N'Sân Long Biên Star', N'23 Nguyễn Văn Cừ', N'Long Biên', N'Hà Nội', N'11', N'Nhan tao', NULL, N'Sân 11 người tiêu chuẩn FIFA.', N'4.7', N'21.0465', N'105.892', N'DaDuyet', N'2', N'1', N'0', NULL, NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'5', N'Sân Thanh Xuân FC', N'56 Nguyễn Trãi', N'Thanh Xuân', N'Hà Nội', N'7', N'Nhan tao', NULL, N'Sân 7 người mới xây.', N'4', N'21.0012', N'105.812', N'DaDuyet', N'2', N'1', N'0', NULL, NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'6', N'Sân Chờ Duyệt', N'99 Test St', N'Nam Từ Liêm', N'Hà Nội', N'5', N'Nhan tao', NULL, N'Đang chờ duyệt.', N'0', N'21.01', N'105.75', N'ChoDuyet', N'2', N'0', N'0', NULL, NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'7', N'Sân Minh Quân Sport', N'45 Nguyễn Thị Thập', N'Quận 7', N'TP. Hồ Chí Minh', N'7', N'Nhan tao', NULL, N'Sân 7 người chuẩn FIFA, mặt cỏ nhân tạo 3D cao cấp, hệ thống đèn LED 2000 lux. Có phòng thay đồ, wifi, nước uống miễn phí.', N'4', N'10.7269', N'106.722', N'DaDuyet', N'2', N'1', N'0', N'May 13 2026  4:01PM', N'N', NULL);
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'8', N'FC Phú Nhuận', N'12 Hoàng Diệu', N'Quận Phú Nhuận', N'TP. Hồ Chí Minh', N'5', N'Nhan tao', NULL, N'Sân 5 người mini chuẩn, thảm cỏ nhân tạo thế hệ mới, khu vực khán giả mát mẻ, âm thanh cổ vũ chuyên nghiệp.', N'4', N'10.7973', N'106.68', N'DaDuyet', N'2', N'1', N'0', N'May 13 2026  4:01PM', NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'9', N'Tân Bình Arena', N'87 Trường Chinh', N'Quận Tân Bình', N'TP. Hồ Chí Minh', N'7', N'Tu nhien', NULL, N'Sân cỏ tự nhiên rộng rãi, mặt sân phẳng, thoát nước tốt. Hệ thống tưới tự động. Bãi đậu xe rộng, an ninh 24/7.', N'5', N'10.8', N'106.652', N'DaDuyet', N'2', N'1', N'0', N'May 13 2026  4:01PM', NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'10', N'Gò Vấp FC', N'221 Quang Trung', N'Quận Gò Vấp', N'TP. Hồ Chí Minh', N'11', N'Nhan tao', NULL, N'Sân 11 người full size, cỏ nhân tạo TPE chính hãng, đạt tiêu chuẩn thi đấu cúp, khán đài 500 chỗ, camera an ninh.', N'4.5', N'10.8381', N'106.684', N'DaDuyet', N'2', N'1', N'0', N'May 13 2026  4:01PM', NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'11', N'Bình Thạnh Sport', N'56 Bạch Đằng', N'Quận Bình Thạnh', N'TP. Hồ Chí Minh', N'5', N'Nhan tao', NULL, N'Sân mini 5 người thoáng mát, cỏ nhân tạo mềm không bị cứng, vị trí trung tâm dễ đến, giá cả hợp lý cho học sinh sinh viên.', N'5', N'10.8136', N'106.708', N'DaDuyet', N'2', N'1', N'0', N'May 13 2026  4:01PM', N'', NULL);
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'12', N'Thủ Đức FC', N'15 Võ Văn Ngân', N'TP. Thủ Đức', N'TP. Hồ Chí Minh', N'7', N'Tu nhien', NULL, N'Sân cỏ tự nhiên xanh mướt, không khí trong lành khu vực đại học, phù hợp tập luyện hàng ngày và thi đấu cuối tuần.', N'4', N'10.8579', N'106.754', N'DaDuyet', N'2', N'1', N'0', N'May 13 2026  4:01PM', NULL, N'0.30');
INSERT INTO [SanBongs] ([Id], [TenSan], [DiaChi], [Quan], [ThanhPho], [LoaiSan], [LoaiCo], [HinhAnh], [MoTa], [DanhGiaTrungBinh], [Latitude], [Longitude], [TrangThaiDuyet], [OwnerId], [DaKyHopDong], [IsHidden], [NgayKyHopDong], [NoiDungHopDong], [TyLeCoc]) VALUES (N'13', N'Quận 12 Arena', N'78 Nguyễn Ảnh Thủ', N'Quận 12', N'TP. Hồ Chí Minh', N'11', N'Nhan tao', NULL, N'Sân 11 người hiện đại nhất khu vực phía Bắc, cỏ nhân tạo mới 2025, đèn pha LED công suất cao, phù hợp thi đấu tối muộn.', N'5', N'10.8654', N'106.646', N'DaDuyet', N'2', N'1', N'0', N'May 13 2026  4:01PM', NULL, N'0.3');
SET IDENTITY_INSERT [SanBongs] OFF;

-- KhungGios (60 rows)
SET IDENTITY_INSERT [KhungGios] ON;
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'1', N'1', N'06:00:00.0000000', N'07:30:00.0000000', N'180000.00', N'220000.00', N'Trong', NULL, N'220000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'2', N'1', N'07:30:00.0000000', N'09:00:00.0000000', N'180000.00', N'220000.00', N'DaDat', NULL, N'220000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'3', N'1', N'09:00:00.0000000', N'10:30:00.0000000', N'160000.00', N'200000.00', N'Trong', NULL, N'200000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'4', N'1', N'15:00:00.0000000', N'16:30:00.0000000', N'160000.00', N'200000.00', N'Trong', NULL, N'200000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'5', N'1', N'16:30:00.0000000', N'18:00:00.0000000', N'200000.00', N'260000.00', N'Trong', NULL, N'260000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'6', N'1', N'18:00:00.0000000', N'19:30:00.0000000', N'250000.00', N'300000.00', N'DaDat', NULL, N'300000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'7', N'1', N'19:30:00.0000000', N'21:00:00.0000000', N'250000.00', N'300000.00', N'Trong', NULL, N'300000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'8', N'2', N'06:00:00.0000000', N'07:30:00.0000000', N'250000.00', N'300000.00', N'Trong', NULL, N'300000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'9', N'2', N'07:30:00.0000000', N'09:00:00.0000000', N'250000.00', N'300000.00', N'Trong', NULL, N'300000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'10', N'2', N'17:00:00.0000000', N'18:30:00.0000000', N'320000.00', N'380000.00', N'DaDat', NULL, N'380000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'11', N'2', N'18:30:00.0000000', N'20:00:00.0000000', N'350000.00', N'420000.00', N'Trong', NULL, N'420000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'12', N'2', N'20:00:00.0000000', N'21:30:00.0000000', N'350000.00', N'420000.00', N'Trong', NULL, N'420000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'13', N'3', N'05:30:00.0000000', N'07:00:00.0000000', N'150000.00', N'180000.00', N'Trong', NULL, N'180000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'14', N'3', N'07:00:00.0000000', N'08:30:00.0000000', N'150000.00', N'180000.00', N'Trong', NULL, N'180000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'15', N'3', N'16:00:00.0000000', N'17:30:00.0000000', N'180000.00', N'220000.00', N'Trong', NULL, N'220000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'16', N'3', N'17:30:00.0000000', N'19:00:00.0000000', N'200000.00', N'250000.00', N'Trong', NULL, N'250000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'17', N'4', N'06:00:00.0000000', N'08:00:00.0000000', N'500000.00', N'600000.00', N'Trong', NULL, N'600000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'18', N'4', N'08:00:00.0000000', N'10:00:00.0000000', N'500000.00', N'600000.00', N'Trong', NULL, N'600000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'19', N'4', N'15:00:00.0000000', N'17:00:00.0000000', N'550000.00', N'650000.00', N'Trong', NULL, N'650000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'20', N'4', N'17:00:00.0000000', N'19:00:00.0000000', N'650000.00', N'780000.00', N'Trong', NULL, N'780000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'21', N'4', N'19:00:00.0000000', N'21:00:00.0000000', N'650000.00', N'780000.00', N'Trong', NULL, N'780000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'22', N'5', N'06:00:00.0000000', N'07:30:00.0000000', N'200000.00', N'240000.00', N'Trong', NULL, N'240000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'23', N'5', N'07:30:00.0000000', N'09:00:00.0000000', N'200000.00', N'240000.00', N'Trong', NULL, N'240000.00', N'Thuong');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'24', N'5', N'17:00:00.0000000', N'18:30:00.0000000', N'280000.00', N'340000.00', N'Trong', NULL, N'340000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'25', N'5', N'18:30:00.0000000', N'20:00:00.0000000', N'300000.00', N'360000.00', N'Trong', NULL, N'360000.00', N'Cao diem');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'26', N'7', N'06:00:00.0000000', N'07:30:00.0000000', N'130000.00', N'180000.00', N'Trong', NULL, N'160000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'27', N'7', N'08:00:00.0000000', N'10:00:00.0000000', N'150000.00', N'200000.00', N'Trong', NULL, N'180000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'28', N'7', N'10:00:00.0000000', N'12:00:00.0000000', N'140000.00', N'190000.00', N'Trong', NULL, N'170000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'29', N'7', N'16:00:00.0000000', N'18:00:00.0000000', N'200000.00', N'270000.00', N'Trong', NULL, N'230000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'30', N'7', N'19:00:00.0000000', N'21:00:00.0000000', N'250000.00', N'320000.00', N'Trong', NULL, N'280000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'31', N'8', N'06:00:00.0000000', N'07:30:00.0000000', N'130000.00', N'180000.00', N'Trong', NULL, N'160000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'32', N'8', N'08:00:00.0000000', N'10:00:00.0000000', N'150000.00', N'200000.00', N'Trong', NULL, N'180000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'33', N'8', N'10:00:00.0000000', N'12:00:00.0000000', N'140000.00', N'190000.00', N'Trong', NULL, N'170000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'34', N'8', N'16:00:00.0000000', N'18:00:00.0000000', N'200000.00', N'270000.00', N'Trong', NULL, N'230000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'35', N'8', N'19:00:00.0000000', N'21:00:00.0000000', N'250000.00', N'320000.00', N'Trong', NULL, N'280000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'36', N'9', N'06:00:00.0000000', N'07:30:00.0000000', N'130000.00', N'180000.00', N'Trong', NULL, N'160000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'37', N'9', N'08:00:00.0000000', N'10:00:00.0000000', N'150000.00', N'200000.00', N'Trong', NULL, N'180000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'38', N'9', N'10:00:00.0000000', N'12:00:00.0000000', N'140000.00', N'190000.00', N'Trong', NULL, N'170000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'39', N'9', N'16:00:00.0000000', N'18:00:00.0000000', N'200000.00', N'270000.00', N'Trong', NULL, N'230000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'40', N'9', N'19:00:00.0000000', N'21:00:00.0000000', N'250000.00', N'320000.00', N'Trong', NULL, N'280000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'41', N'10', N'06:00:00.0000000', N'07:30:00.0000000', N'130000.00', N'180000.00', N'Trong', NULL, N'160000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'42', N'10', N'08:00:00.0000000', N'10:00:00.0000000', N'150000.00', N'200000.00', N'Trong', NULL, N'180000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'43', N'10', N'10:00:00.0000000', N'12:00:00.0000000', N'140000.00', N'190000.00', N'Trong', NULL, N'170000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'44', N'10', N'16:00:00.0000000', N'18:00:00.0000000', N'200000.00', N'270000.00', N'Trong', NULL, N'230000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'45', N'10', N'19:00:00.0000000', N'21:00:00.0000000', N'250000.00', N'320000.00', N'Trong', NULL, N'280000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'46', N'11', N'06:00:00.0000000', N'07:30:00.0000000', N'130000.00', N'180000.00', N'Trong', NULL, N'160000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'47', N'11', N'08:00:00.0000000', N'10:00:00.0000000', N'150000.00', N'200000.00', N'Trong', NULL, N'180000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'48', N'11', N'10:00:00.0000000', N'12:00:00.0000000', N'140000.00', N'190000.00', N'Trong', NULL, N'170000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'49', N'11', N'16:00:00.0000000', N'18:00:00.0000000', N'200000.00', N'270000.00', N'Trong', NULL, N'230000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'50', N'11', N'19:00:00.0000000', N'21:00:00.0000000', N'250000.00', N'320000.00', N'Trong', NULL, N'280000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'51', N'12', N'06:00:00.0000000', N'07:30:00.0000000', N'130000.00', N'180000.00', N'Trong', NULL, N'160000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'52', N'12', N'08:00:00.0000000', N'10:00:00.0000000', N'150000.00', N'200000.00', N'Trong', NULL, N'180000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'53', N'12', N'10:00:00.0000000', N'12:00:00.0000000', N'140000.00', N'190000.00', N'Trong', NULL, N'170000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'54', N'12', N'16:00:00.0000000', N'18:00:00.0000000', N'200000.00', N'270000.00', N'Trong', NULL, N'230000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'55', N'12', N'19:00:00.0000000', N'21:00:00.0000000', N'250000.00', N'320000.00', N'Trong', NULL, N'280000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'56', N'13', N'06:00:00.0000000', N'07:30:00.0000000', N'130000.00', N'180000.00', N'Trong', NULL, N'160000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'57', N'13', N'08:00:00.0000000', N'10:00:00.0000000', N'150000.00', N'200000.00', N'Trong', NULL, N'180000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'58', N'13', N'10:00:00.0000000', N'12:00:00.0000000', N'140000.00', N'190000.00', N'Trong', NULL, N'170000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'59', N'13', N'16:00:00.0000000', N'18:00:00.0000000', N'200000.00', N'270000.00', N'Trong', NULL, N'230000.00', N'ThuongNgay');
INSERT INTO [KhungGios] ([Id], [SanBongId], [GioBatDau], [GioKetThuc], [Gia], [GiaGioVang], [TrangThai], [ThoiGianHetGiuCho], [GiaCuoiTuan], [LoaiNgay]) VALUES (N'60', N'13', N'19:00:00.0000000', N'21:00:00.0000000', N'250000.00', N'320000.00', N'Trong', NULL, N'280000.00', N'ThuongNgay');
SET IDENTITY_INSERT [KhungGios] OFF;

-- DatSans (18 rows)
SET IDENTITY_INSERT [DatSans] ON;
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'1', N'3', N'6', N'May 15 2026 10:09AM', N'75000.00', N'ABC12345', N'DaXacNhan', N'May 13 2026 10:09AM', NULL, NULL, NULL, NULL, N'250000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'2', N'3', N'10', N'May 16 2026 10:09AM', N'105000.00', N'DEF67890', N'ChoDuyet', N'May 13 2026 10:09AM', NULL, NULL, NULL, NULL, N'350000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'3', N'6', N'2', N'May 13 2026 12:00AM', N'54000.00', N'6E06A845', N'DaXacNhan', N'May 13 2026  3:54PM', NULL, NULL, NULL, NULL, N'0.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'4', N'4', N'26', N'Apr 10 2025 12:00AM', N'45000.00', N'PH250410A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'150000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'5', N'4', N'31', N'Apr 12 2025 12:00AM', N'45000.00', N'PH250412A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'150000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'6', N'4', N'36', N'Apr 15 2025 12:00AM', N'42000.00', N'PH250415A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'140000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'7', N'4', N'41', N'Apr 20 2025 12:00AM', N'60000.00', N'PH250420A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'200000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'8', N'4', N'46', N'Apr 22 2025 12:00AM', N'60000.00', N'PH250422A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'200000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'9', N'4', N'51', N'Apr 25 2025 12:00AM', N'60000.00', N'PH250425A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'200000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'10', N'4', N'56', N'Apr 28 2025 12:00AM', N'75000.00', N'PH250428A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'250000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'11', N'4', N'29', N'May  1 2025 12:00AM', N'60000.00', N'PH250501A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'200000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'12', N'4', N'34', N'May  5 2025 12:00AM', N'75000.00', N'PH250505A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'250000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'13', N'4', N'44', N'May  8 2025 12:00AM', N'60000.00', N'PH250508A', N'HoanThanh', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'200000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'14', N'4', N'27', N'May 20 2026 12:00AM', N'45000.00', N'PH260520A', N'DaXacNhan', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'150000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'15', N'4', N'32', N'May 21 2026 12:00AM', N'45000.00', N'PH260521A', N'DaXacNhan', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'150000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'16', N'4', N'38', N'May 22 2026 12:00AM', N'42000.00', N'PH260522A', N'DaXacNhan', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'140000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'17', N'4', N'43', N'May 23 2026 12:00AM', N'60000.00', N'PH260523A', N'DaXacNhan', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'200000.00');
INSERT INTO [DatSans] ([Id], [UserId], [KhungGioId], [NgayThiDau], [TienCoc], [MaXacNhan], [TrangThai], [ThoiGianTao], [GhiChuSuCo], [LoaiSuCo], [StaffCheckInId], [StaffCheckOutId], [TongTien]) VALUES (N'18', N'4', N'49', N'May 24 2026 12:00AM', N'75000.00', N'PH260524A', N'DaXacNhan', N'May 13 2026  4:04PM', NULL, NULL, NULL, NULL, N'250000.00');
SET IDENTITY_INSERT [DatSans] OFF;

-- DanhGias (11 rows)
SET IDENTITY_INSERT [DanhGias] ON;
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'1', N'1', N'3', N'5', N'Sân rất đẹp, cỏ mới, nhân viên nhiệt tình!', N'May 13 2026 10:09AM', N'1');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'2', N'7', N'4', N'5', N'Sân rất đẹp, mặt cỏ mềm, ánh đèn sáng. Nhân viên thân thiện, sẽ quay lại!', N'May 13 2026  4:04PM', N'4');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'3', N'8', N'4', N'4', N'Sân nhỏ gọn, phù hợp đá 5 người. Giá cả hợp lý. Thiếu chỗ để đồ nhưng OK.', N'May 13 2026  4:04PM', N'5');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'4', N'9', N'4', N'5', N'Cỏ tự nhiên xanh mướt, không khí mát mẻ. Đây là sân yêu thích của tôi!', N'May 13 2026  4:04PM', N'6');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'5', N'10', N'4', N'4', N'Sân 11 người chất lượng tốt, khán đài rộng. Bãi xe hơi chật vào cuối tuần.', N'May 13 2026  4:04PM', N'7');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'6', N'11', N'4', N'5', N'Vị trí đẹp, gần trung tâm. Cỏ nhân tạo mới, êm chân. Nhân viên nhiệt tình.', N'May 13 2026  4:04PM', N'8');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'7', N'12', N'4', N'4', N'Sân OK, view đẹp. Cỏ tự nhiên tốt nhưng đôi khi bị trơn sau mưa.', N'May 13 2026  4:04PM', N'9');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'8', N'13', N'4', N'5', N'Sân 11 người mới nhất khu vực, đèn LED siêu sáng đá tối rất rõ. 5 sao!', N'May 13 2026  4:04PM', N'10');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'9', N'7', N'4', N'3', N'Sân tốt nhưng giờ vàng hơi đắt. Mong có thêm chương trình khuyến mãi.', N'May 13 2026  4:04PM', N'11');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'10', N'8', N'4', N'4', N'Đặt sân online tiện lợi, check-in nhanh. Cỏ sạch, sân thoáng.', N'May 13 2026  4:04PM', N'12');
INSERT INTO [DanhGias] ([Id], [SanBongId], [UserId], [SoSao], [NhanXet], [NgayDanhGia], [DatSanId]) VALUES (N'11', N'10', N'4', N'5', N'Tuyệt vời! Nhân viên hỗ trợ nhiệt tình, sân rộng, giá phải chăng. Recommend!', N'May 13 2026  4:04PM', N'13');
SET IDENTITY_INSERT [DanhGias] OFF;

-- DichVus (34 rows)
SET IDENTITY_INSERT [DichVus] ON;
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'3', N'Nước uống', N'15000.00', N'Nước lọc / nước ngọt', N'5', N'1', N'1', N'99');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'4', N'Thuê bóng', N'30000.00', N'Bóng Size 4/5', N'6', N'1', N'1', N'10');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'5', N'Thuê trọng tài', N'100000.00', N'Trọng tài kinh nghiệm', N'7', N'1', N'1', N'3');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'6', N'Thuê áo đấu', N'20000.00', N'Áo đấu có số', N'8', N'1', N'1', N'19');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'7', N'Nước uống', N'15000.00', N'Nước lọc', N'5', N'1', N'2', N'80');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'8', N'Thuê bóng', N'30000.00', N'Bóng Size 4/5', N'6', N'1', N'2', N'8');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'37', N'Nước uống', N'15000.00', NULL, N'5', N'1', N'7', N'50');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'38', N'Thuê bóng', N'30000.00', NULL, N'6', N'1', N'7', N'10');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'39', N'Thuê trọng tài', N'150000.00', NULL, N'7', N'1', N'7', N'5');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'40', N'Thuê áo', N'20000.00', NULL, N'8', N'1', N'7', N'20');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'41', N'Nước uống', N'15000.00', NULL, N'5', N'1', N'8', N'50');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'42', N'Thuê bóng', N'30000.00', NULL, N'6', N'1', N'8', N'10');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'43', N'Thuê trọng tài', N'150000.00', NULL, N'7', N'1', N'8', N'5');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'44', N'Thuê áo', N'20000.00', NULL, N'8', N'1', N'8', N'20');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'45', N'Nước uống', N'15000.00', NULL, N'5', N'1', N'9', N'50');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'46', N'Thuê bóng', N'30000.00', NULL, N'6', N'1', N'9', N'10');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'47', N'Thuê trọng tài', N'150000.00', NULL, N'7', N'1', N'9', N'5');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'48', N'Thuê áo', N'20000.00', NULL, N'8', N'1', N'9', N'20');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'49', N'Nước uống', N'15000.00', NULL, N'5', N'1', N'10', N'50');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'50', N'Thuê bóng', N'30000.00', NULL, N'6', N'1', N'10', N'10');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'51', N'Thuê trọng tài', N'150000.00', NULL, N'7', N'1', N'10', N'5');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'52', N'Thuê áo', N'20000.00', NULL, N'8', N'1', N'10', N'20');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'53', N'Nước uống', N'15000.00', NULL, N'5', N'1', N'11', N'50');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'54', N'Thuê bóng', N'30000.00', NULL, N'6', N'1', N'11', N'10');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'55', N'Thuê trọng tài', N'150000.00', NULL, N'7', N'1', N'11', N'5');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'56', N'Thuê áo', N'20000.00', NULL, N'8', N'1', N'11', N'20');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'57', N'Nước uống', N'15000.00', NULL, N'5', N'1', N'12', N'50');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'58', N'Thuê bóng', N'30000.00', NULL, N'6', N'1', N'12', N'10');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'59', N'Thuê trọng tài', N'150000.00', NULL, N'7', N'1', N'12', N'5');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'60', N'Thuê áo', N'20000.00', NULL, N'8', N'1', N'12', N'20');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'61', N'Nước uống', N'15000.00', NULL, N'5', N'1', N'13', N'50');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'62', N'Thuê bóng', N'30000.00', NULL, N'6', N'1', N'13', N'10');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'63', N'Thuê trọng tài', N'150000.00', NULL, N'7', N'1', N'13', N'5');
INSERT INTO [DichVus] ([Id], [TenDichVu], [Gia], [MoTa], [DanhMucDichVuId], [IsActive], [SanBongId], [TonKho]) VALUES (N'64', N'Thuê áo', N'20000.00', NULL, N'8', N'1', N'13', N'20');
SET IDENTITY_INSERT [DichVus] OFF;

-- Matchmakings (7 rows)
SET IDENTITY_INSERT [Matchmakings] ON;
INSERT INTO [Matchmakings] ([Id], [DatSanId], [UserId], [TieuDe], [MoTa], [SoNguoiCanThem], [TrangThai], [NgayDang]) VALUES (N'1', N'1', N'3', N'Cần thêm 2 tiền đạo — Sân Cầu Giấy 18h', N'Team trình độ trung bình, chơi vui là chính!', N'2', N'DangTim', N'May 13 2026 10:09AM');
INSERT INTO [Matchmakings] ([Id], [DatSanId], [UserId], [TieuDe], [MoTa], [SoNguoiCanThem], [TrangThai], [NgayDang]) VALUES (N'2', N'3', N'6', N'CÂN HẾT HÀ NỘI', NULL, N'1', N'DangTim', N'May 13 2026  3:54PM');
INSERT INTO [Matchmakings] ([Id], [DatSanId], [UserId], [TieuDe], [MoTa], [SoNguoiCanThem], [TrangThai], [NgayDang]) VALUES (N'3', N'4', N'4', N'Tìm đội đá giao lưu cuối tuần - Quận 7', N'Team FC Bạch Đằng cần tìm đối thủ. Trình độ phong trào, vui vẻ là chính. Sân đẹp, có đủ dịch vụ.', N'7', N'TimKiem', N'May 13 2026  4:06PM');
INSERT INTO [Matchmakings] ([Id], [DatSanId], [UserId], [TieuDe], [MoTa], [SoNguoiCanThem], [TrangThai], [NgayDang]) VALUES (N'4', N'5', N'4', N'FC Sinh viên tìm đội 5 người - Phú Nhuận', N'Nhóm 5 sinh viên RMIT cần tìm thêm 5 người đá cùng. Kỹ thuật khá, chơi nhanh. Ưu tiên có kinh nghiệm.', N'5', N'TimKiem', N'May 13 2026  4:06PM');
INSERT INTO [Matchmakings] ([Id], [DatSanId], [UserId], [TieuDe], [MoTa], [SoNguoiCanThem], [TrangThai], [NgayDang]) VALUES (N'5', N'6', N'4', N'Tìm đối thủ 7 người - Tân Bình', N'FC Thứ Bảy đang tìm đội đá giao lưu mỗi cuối tuần. Sân cỏ tự nhiên đẹp, ai quan tâm inbox ngay!', N'7', N'TimKiem', N'May 13 2026  4:06PM');
INSERT INTO [Matchmakings] ([Id], [DatSanId], [UserId], [TieuDe], [MoTa], [SoNguoiCanThem], [TrangThai], [NgayDang]) VALUES (N'6', N'7', N'4', N'Cần gấp đội 11 người - Gò Vấp', N'Team Gò Vấp FC cần tìm đối thủ cho trận cuối tuần. Sân 11 người tiêu chuẩn. Ai muốn chơi liên hệ!', N'11', N'TimKiem', N'May 13 2026  4:06PM');
INSERT INTO [Matchmakings] ([Id], [DatSanId], [UserId], [TieuDe], [MoTa], [SoNguoiCanThem], [TrangThai], [NgayDang]) VALUES (N'7', N'8', N'4', N'Văn phòng team tìm đội 5 người - Bình Thạnh', N'Team công sở 5 người tìm đội đá thứ 4 hàng tuần. Bao sân, bao nước. Đến chơi cho vui!', N'5', N'TimKiem', N'May 13 2026  4:06PM');
SET IDENTITY_INSERT [Matchmakings] OFF;

-- VungKhuVucs (2 rows)
SET IDENTITY_INSERT [VungKhuVucs] ON;
INSERT INTO [VungKhuVucs] ([Id], [TenVung], [MoTa], [TyLeHoaHong], [MauSac], [Lat], [Lng], [DefaultZoom], [ThuTu], [IsActive]) VALUES (N'1', N'Nội thành HN', N'Các quận nội thành', N'0.10', N'#16C47F', N'21.0245', N'105.841', N'13', N'1', N'1');
INSERT INTO [VungKhuVucs] ([Id], [TenVung], [MoTa], [TyLeHoaHong], [MauSac], [Lat], [Lng], [DefaultZoom], [ThuTu], [IsActive]) VALUES (N'2', N'Ngoại thành HN', N'Các quận ngoại thành', N'0.08', N'#0EA5E9', N'21.05', N'105.78', N'12', N'2', N'1');
SET IDENTITY_INSERT [VungKhuVucs] OFF;

ALTER TABLE SanBongs ADD
    ThoiGianGiuCho INT NOT NULL DEFAULT 15,
    ThoiGianHuyTruocGioDa INT NOT NULL DEFAULT 120,
    PhanTramHoanCocDungHan DECIMAL(3,2) NOT NULL DEFAULT 1.00,
    PhanTramHoanCocTreHan DECIMAL(3,2) NOT NULL DEFAULT 0.00;

ALTER TABLE DanhGias ADD PhanHoiOwner NVARCHAR(MAX) NULL, NgayPhanHoi DATETIME NULL;