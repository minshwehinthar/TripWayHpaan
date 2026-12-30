/* ============================================================
   Upgrade 19 : demo customers, drivers and trips

   Data only. This seeds a small, ordinary set of accounts and the
   trips they took, so a fresh install has rows on the admin
   customer and driver lists, the dashboards, the reports and both
   history pages. No page, markup or style is touched - the seed
   is written straight to the tables.

   Safe to run against a database that already holds real
   accounts, because nothing is inserted twice:
     * every demo customer and driver carries a @tripway.demo
       email, and each row is guarded by the same NOT EXISTS;
     * the demo emails cannot collide with a real sign-up, so the
       accounts stand apart from whoever is already on file;
     * the trips are written once - only while the demo customers
       still have no trips of their own - and each one hangs off a
       demo customer and a demo driver, so the whole set can be
       deleted cleanly without disturbing anybody else's history.

   Credentials (salted SHA-256 stored as SALT$HASH, exactly the
   format Helper/AuthHelper.cs writes and reads):
       demo customers -> asdffdsa1
       demo drivers   -> asdffdsa1
   ============================================================ */

SET NOCOUNT ON;

DECLARE @customerHash NVARCHAR(256) =
    N'a1b2c3d4e5f60718293a4b5c6d7e8f90$6c3763a9f7f92eccc319b46156c7a11eab1729a4dcef82c570582dff630f5147';
DECLARE @driverHash NVARCHAR(256) =
    N'a1b2c3d4e5f60718293a4b5c6d7e8f90$6c3763a9f7f92eccc319b46156c7a11eab1729a4dcef82c570582dff630f5147';

/* ---------------- demo customers ---------------- */

INSERT INTO Customers (FullName, Email, PasswordHash, PhoneNumber, ProfilePhotoUrl, Gender, DefaultAddress, Status, CreatedAt)
SELECT v.FullName, v.Email, @customerHash, v.PhoneNumber, v.ProfilePhotoUrl, v.Gender, v.DefaultAddress, N'Active', v.CreatedAt
FROM (VALUES
    (N'Aung Myat Thu',   N'aungmyat.thu@tripway.demo',   N'09771000001', N'Uploads/ProfilePhotos/Profile_2002_639267948544375227.jpeg', N'Male',   N'Hpa-An, Kayin State', DATEADD(DAY, -90, SYSUTCDATETIME())),
    (N'Su Myat Noe',     N'sumyat.noe@tripway.demo',     N'09771000002', N'Uploads/ProfilePhotos/Profile_2003_639267948435198418.jpeg', N'Female', N'Hpa-An, Kayin State', DATEADD(DAY, -80, SYSUTCDATETIME())),
    (N'Kyaw Zin Htet',   N'kyawzin.htet@tripway.demo',   N'09771000003', N'Uploads/ProfilePhotos/Profile_639267949063786146.jpeg',     N'Male',   N'Hpa-An, Kayin State', DATEADD(DAY, -70, SYSUTCDATETIME())),
    (N'Hnin Ei Phyu',    N'hninei.phyu@tripway.demo',    N'09771000004', N'Uploads/ProfilePhotos/Profile_639268100132898038.png',      N'Female', N'Hpa-An, Kayin State', DATEADD(DAY, -60, SYSUTCDATETIME())),
    (N'Zaw Min Htun',    N'zawmin.htun@tripway.demo',    N'09771000005', N'Uploads/ProfilePhotos/Profile_639268973661066530.jpeg',     N'Male',   N'Hpa-An, Kayin State', DATEADD(DAY, -45, SYSUTCDATETIME())),
    (N'Thiri Aung',      N'thiri.aung@tripway.demo',     N'09771000006', N'Uploads/ProfilePhotos/Profile_639268974739915352.jpeg',     N'Female', N'Hpa-An, Kayin State', DATEADD(DAY, -30, SYSUTCDATETIME()))
) AS v(FullName, Email, PhoneNumber, ProfilePhotoUrl, Gender, DefaultAddress, CreatedAt)
WHERE NOT EXISTS (SELECT 1 FROM Customers c WHERE c.Email = v.Email);

/* ---------------- demo drivers ---------------- */

/* One driver per vehicle the platform runs, each already approved for KYC and
   pointing at the same demo-style photo files the uploader writes, so the
   driver list, the detail page and the vehicle badge all render completely. */
INSERT INTO Drivers (FullName, Email, PasswordHash, PhoneNumber, NRCNumber, NRCPhotoUrl, NRCPhotoBackUrl,
                     LicenseNumber, LicensePhotoUrl, LicensePhotoBackUrl,
                     VehicleTypeID, VehiclePlateNumber, VehiclePhotoUrl, VehicleRegDocUrl, SeatCapacity,
                     ProfilePhotoUrl, KBZPayNumber, WavePayNumber, KYCStatus, IsOnline,
                     CurrentLat, CurrentLng, AverageRating, CreatedAt)
SELECT v.FullName, v.Email, @driverHash, v.PhoneNumber, v.NRCNumber, v.NRCPhotoUrl, v.NRCPhotoBackUrl,
       v.LicenseNumber, v.LicensePhotoUrl, v.LicensePhotoBackUrl,
       v.VehicleTypeID, v.VehiclePlateNumber, v.VehiclePhotoUrl, v.VehicleRegDocUrl, v.SeatCapacity,
       v.ProfilePhotoUrl, v.KBZPayNumber, v.WavePayNumber, N'Approved', v.IsOnline,
       v.CurrentLat, v.CurrentLng, v.AverageRating, v.CreatedAt
FROM (VALUES
    (N'Maung Maung',   N'maung.maung@tripway.demo',   N'09771001001', N'12/HPA(N)123456', N'Uploads/NRCPhotos/NRC_1_639268968090990675.jpg',    N'Uploads/NRCPhotos/NRCBack_1_639268968091020516.jpeg',    N'B-7012345', N'Uploads/LicensePhotos/License_1_639268968091084143.jpeg', N'Uploads/LicensePhotos/LicenseBack_639272161204750686.jpeg', 1, N'HPA-1201', N'Uploads/VehiclePhotos/Vehicle_1_639268968091114137.jpeg',    N'Uploads/RegDocs/RegDoc_1_639268968091225524.jpeg',    1,  N'Uploads/DriverPhotos/Profile_1_639268968090980513.jpeg',    N'09771001001', NULL,            CAST(1 AS BIT), CAST(16.890560 AS DECIMAL(9,6)), CAST(97.633330 AS DECIMAL(9,6)), CAST(4.60 AS DECIMAL(3,2)), DATEADD(DAY, -85, SYSUTCDATETIME())),
    (N'Aye Chan',      N'aye.chan@tripway.demo',      N'09771001002', N'12/HPA(N)223456', N'Uploads/NRCPhotos/NRC_2_639268963261397902.jpg',    N'Uploads/NRCPhotos/NRCBack_2_639268963261401362.jpeg',    N'B-7023456', N'Uploads/LicensePhotos/License_2_639268963261421437.jpeg', NULL,                                                          2, N'HPA-1202', N'Uploads/VehiclePhotos/Vehicle_2_639268963261461610.jpeg',    N'Uploads/RegDocs/RegDoc_2_639268963261601332.jpeg',    4,  N'Uploads/DriverPhotos/Profile_2_639268963261377640.jpg',    N'09771001002', N'09771001002',  CAST(1 AS BIT), CAST(16.886100 AS DECIMAL(9,6)), CAST(97.629900 AS DECIMAL(9,6)), CAST(4.40 AS DECIMAL(3,2)), DATEADD(DAY, -75, SYSUTCDATETIME())),
    (N'Nay Lin Htet',  N'naylin.htet@tripway.demo',   N'09771001003', N'12/HPA(N)323456', N'Uploads/NRCPhotos/NRC_3_639268962381008049.jpg',    N'Uploads/NRCPhotos/NRCBack_3_639268962381008049.jpeg',    N'B-7034567', N'Uploads/LicensePhotos/License_3_639268962381018043.jpeg', NULL,                                                          3, N'HPA-1203', N'Uploads/VehiclePhotos/Vehicle_3_639268962381048050.jpeg',    N'Uploads/RegDocs/RegDoc_3_639268962381068825.jpeg',    4,  N'Uploads/DriverPhotos/Profile_3_639268962380988972.jpg',    NULL,           N'09771001003',  CAST(0 AS BIT), CAST(16.893400 AS DECIMAL(9,6)), CAST(97.640100 AS DECIMAL(9,6)), CAST(4.80 AS DECIMAL(3,2)), DATEADD(DAY, -65, SYSUTCDATETIME())),
    (N'Soe Moe Aung',  N'soemoe.aung@tripway.demo',   N'09771001004', N'12/HPA(N)423456', N'Uploads/NRCPhotos/NRC_4_639268964157870115.jpg',    N'Uploads/NRCPhotos/NRCBack_4_639268964157890305.jpeg',    N'B-7045678', N'Uploads/LicensePhotos/License_4_639268964157974264.jpeg', NULL,                                                          4, N'HPA-1204', N'Uploads/VehiclePhotos/Vehicle_4_639268964158080960.jpeg',    N'Uploads/RegDocs/RegDoc_4_639268964158150960.jpeg',    10, N'Uploads/DriverPhotos/Profile_4_639268964157767338.jpeg',    N'09771001004', N'09771001004',  CAST(1 AS BIT), CAST(16.879200 AS DECIMAL(9,6)), CAST(97.624500 AS DECIMAL(9,6)), CAST(4.70 AS DECIMAL(3,2)), DATEADD(DAY, -55, SYSUTCDATETIME())),
    (N'Thet Naing',    N'thet.naing@tripway.demo',    N'09771001005', N'12/HPA(N)523456', N'Uploads/NRCPhotos/NRC_1002_639268966871755193.jpg', N'Uploads/NRCPhotos/NRCBack_1002_639268966871775196.jpeg', N'B-7056789', N'Uploads/LicensePhotos/License_1002_639268966871805261.jpeg', NULL,                                                        1, N'HPA-1205', N'Uploads/VehiclePhotos/Vehicle_1002_639268966871885360.jpeg', N'Uploads/RegDocs/RegDoc_1002_639268966872211892.jpeg', 1,  N'Uploads/DriverPhotos/Profile_1002_639268966871720393.jpeg', N'09771001005', NULL,            CAST(0 AS BIT), CAST(16.898700 AS DECIMAL(9,6)), CAST(97.628800 AS DECIMAL(9,6)), CAST(4.20 AS DECIMAL(3,2)), DATEADD(DAY, -40, SYSUTCDATETIME())),
    (N'Kyi Phyu',      N'kyi.phyu@tripway.demo',      N'09771001006', N'12/HPA(N)623456', N'Uploads/NRCPhotos/NRC_1003_639268958830677108.jpg', N'Uploads/NRCPhotos/NRCBack_1003_639268957086070530.jpeg', N'B-7067890', N'Uploads/LicensePhotos/License_1003_639268960028723618.jpeg', NULL,                                                        3, N'HPA-1206', N'Uploads/VehiclePhotos/Vehicle_1003_639268957086090968.jpeg', N'Uploads/RegDocs/RegDoc_1003_639268957086112159.jpeg', 4,  N'Uploads/DriverPhotos/Profile_1003_639268957086059355.jpg',    N'09771001006', N'09771001006',  CAST(1 AS BIT), CAST(16.884900 AS DECIMAL(9,6)), CAST(97.644700 AS DECIMAL(9,6)), CAST(4.90 AS DECIMAL(3,2)), DATEADD(DAY, -25, SYSUTCDATETIME()))
) AS v(FullName, Email, PhoneNumber, NRCNumber, NRCPhotoUrl, NRCPhotoBackUrl, LicenseNumber, LicensePhotoUrl,
       LicensePhotoBackUrl, VehicleTypeID, VehiclePlateNumber, VehiclePhotoUrl, VehicleRegDocUrl, SeatCapacity,
       ProfilePhotoUrl, KBZPayNumber, WavePayNumber, IsOnline, CurrentLat, CurrentLng, AverageRating, CreatedAt)
WHERE NOT EXISTS (SELECT 1 FROM Drivers d WHERE d.Email = v.Email);

/* ---------------- demo trips ---------------- */

/* One trip per demo customer-driver pair, spread across the last four weeks.
   Every fifth pair that comes up cancelled is left cancelled and every other
   pair is completed, so the status breakdown, the paid/unpaid split and the
   charts all have both sides. Fares come off the same FareRates row the
   booking page quotes, and the timestamps are UTC like every other trip. */
DECLARE @places TABLE (ix INT PRIMARY KEY, Name NVARCHAR(150), Lat DECIMAL(9,6), Lng DECIMAL(9,6));
INSERT INTO @places (ix, Name, Lat, Lng) VALUES
    (1, N'Hpa-An Town Centre',  CAST(16.890560 AS DECIMAL(9,6)), CAST(97.633330 AS DECIMAL(9,6))),
    (2, N'Mount Zwegabin',      CAST(16.855000 AS DECIMAL(9,6)), CAST(97.656100 AS DECIMAL(9,6))),
    (3, N'Kawgun Cave',         CAST(16.746200 AS DECIMAL(9,6)), CAST(97.651800 AS DECIMAL(9,6))),
    (4, N'Saddan Cave',         CAST(16.656200 AS DECIMAL(9,6)), CAST(97.648200 AS DECIMAL(9,6))),
    (5, N'Kyauk Ka Lat Pagoda', CAST(16.912400 AS DECIMAL(9,6)), CAST(97.729500 AS DECIMAL(9,6))),
    (6, N'Kan Thar Yar Lake',   CAST(16.881100 AS DECIMAL(9,6)), CAST(97.632900 AS DECIMAL(9,6)));

;WITH demo_pairs AS (
    SELECT c.CustomerID, d.DriverID, d.VehicleTypeID,
           ROW_NUMBER() OVER (ORDER BY c.CustomerID, d.DriverID) AS rn
    FROM Customers c
    CROSS JOIN Drivers d
    WHERE c.Email LIKE N'%@tripway.demo'
      AND d.Email LIKE N'%@tripway.demo'
)
INSERT INTO Trips (CustomerID, DriverID, VehicleTypeID, ServiceTypeID,
                   PickupLat, PickupLng, PickupAddress,
                   DropoffLat, DropoffLng, DropoffAddress,
                   EstimatedKm, Hours, Fare, Status,
                   RequestedAt, AcceptedAt, ArrivedAt, StartedAt, CompletedAt,
                   PaymentMethod, PaymentStatus, CancelReason, CancelledByRole)
SELECT
    p.CustomerID, p.DriverID, p.VehicleTypeID, 1,
    pf.Lat, pf.Lng, pf.Name,
    pt.Lat, pt.Lng, pt.Name,
    km.km, NULL,
    ROUND(ISNULL(fr.PerKmRate, 1000) * km.km, 0),
    CASE WHEN p.rn % 6 = 0 THEN N'Cancelled' ELSE N'Completed' END,
    req.dt,
    CASE WHEN p.rn % 6 = 0 THEN NULL ELSE DATEADD(MINUTE,  2 + p.rn % 4, req.dt) END,
    CASE WHEN p.rn % 6 = 0 THEN NULL ELSE DATEADD(MINUTE,  5 + p.rn % 4, req.dt) END,
    CASE WHEN p.rn % 6 = 0 THEN NULL ELSE DATEADD(MINUTE,  8 + p.rn % 3, req.dt) END,
    CASE WHEN p.rn % 6 = 0 THEN NULL ELSE DATEADD(MINUTE, 25 + p.rn % 35, req.dt) END,
    CASE WHEN p.rn % 6 = 0 THEN NULL ELSE CHOOSE(1 + p.rn % 3, N'Cash', N'KPay', N'WavePay') END,
    CASE WHEN p.rn % 6 = 0 THEN N'Unpaid' ELSE N'Paid' END,
    CASE WHEN p.rn % 6 = 0 THEN N'Customer changed their plans.' ELSE NULL END,
    CASE WHEN p.rn % 6 = 0 THEN N'Customer' ELSE NULL END
FROM demo_pairs p
JOIN @places pf ON pf.ix = 1 + (p.rn % 6)
JOIN @places pt ON pt.ix = 1 + ((p.rn + 2) % 6)
JOIN FareRates fr ON fr.VehicleTypeID = p.VehicleTypeID
CROSS APPLY (SELECT CAST(3 + (p.rn % 12) AS DECIMAL(8,2)) AS km) km
CROSS APPLY (SELECT DATEADD(MINUTE, -1 * (p.rn * 37),
                    DATEADD(DAY, -1 * (p.rn % 28), SYSUTCDATETIME())) AS dt) req
WHERE NOT EXISTS (
    SELECT 1
    FROM Trips t
    INNER JOIN Customers c ON c.CustomerID = t.CustomerID
    WHERE c.Email LIKE N'%@tripway.demo');

PRINT 'Upgrade 19 applied: demo customers, drivers and trips seeded.';
GO
