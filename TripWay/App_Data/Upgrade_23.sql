/* ============================================================
   Upgrade 23 : real seed data (customers, drivers, hotels, trips,
   payments, ratings, students, and support chats)

   Password for every seeded customer and driver: asdffdsa1
   (stored as salted SHA-256, the format AuthHelper expects).
   Idempotent: each block guards on its own natural key.
   ============================================================ */

SET NOCOUNT ON;

DECLARE @pw NVARCHAR(256) =
    N'a1b2c3d4e5f60718293a4b5c6d7e8f90$6c3763a9f7f92eccc319b46156c7a11eab1729a4dcef82c570582dff630f5147';

/* Bring existing demo accounts to the same password so every customer/driver
   account in the system can sign in with asdffdsa1. */
UPDATE Customers SET PasswordHash = @pw WHERE Email LIKE N'%@tripway.demo';
UPDATE Drivers   SET PasswordHash = @pw WHERE Email LIKE N'%@tripway.demo';

/* ---------------- customers ---------------- */
INSERT INTO Customers (FullName, Email, PasswordHash, PhoneNumber, ProfilePhotoUrl, Gender, DefaultAddress, Status, CreatedAt)
SELECT v.FullName, v.Email, @pw, v.Phone, NULL, v.Gender, v.Address, N'Active', v.CreatedAt
FROM (VALUES
    (N'Min Khant Oo',     N'minkhant.oo@gmail.com',     N'09781234001', N'Male',   N'No. 12, Zaydan Road, Hpa-An, Kayin State',        DATEADD(DAY,-120,SYSUTCDATETIME())),
    (N'Ei Mon Kyaw',      N'eimon.kyaw@gmail.com',      N'09781234002', N'Female', N'No. 45, Thiri Mingalar Ward, Hpa-An',             DATEADD(DAY,-110,SYSUTCDATETIME())),
    (N'Naing Win Htun',   N'naingwin.htun@gmail.com',   N'09781234003', N'Male',   N'Myat Lay Road, Hpa-An, Kayin State',              DATEADD(DAY,-95, SYSUTCDATETIME())),
    (N'Yadanar Phyo',     N'yadanar.phyo@gmail.com',     N'09781234004', N'Female', N'No. 8, Zwekabin Street, Hpa-An',                  DATEADD(DAY,-80, SYSUTCDATETIME())),
    (N'Thiha Zaw',        N'thiha.zaw@gmail.com',        N'09781234005', N'Male',   N'Near Kan Thar Yar Lake, Hpa-An',                  DATEADD(DAY,-70, SYSUTCDATETIME())),
    (N'Htet Htet Aung',   N'htethtet.aung@gmail.com',   N'09781234006', N'Female', N'No. 23, Bayintnaung Road, Hpa-An',                DATEADD(DAY,-60, SYSUTCDATETIME())),
    (N'Pyae Sone Aung',   N'pyaesone.aung@gmail.com',   N'09781234007', N'Male',   N'Hpa-An University Road, Hpa-An',                  DATEADD(DAY,-45, SYSUTCDATETIME())),
    (N'May Thu Kyaw',     N'maythu.kyaw@gmail.com',     N'09781234008', N'Female', N'No. 5, Shwe Yin Myaw Pagoda Road, Hpa-An',       DATEADD(DAY,-30, SYSUTCDATETIME())),
    (N'Ko Ko Latt',       N'koko.latt@gmail.com',       N'09781234009', N'Male',   N'Kayin State Government Office Road, Hpa-An',      DATEADD(DAY,-20, SYSUTCDATETIME())),
    (N'Wai Yan Moe',      N'waiyan.moe@gmail.com',      N'09781234010', N'Male',   N'No. 77, Padauk Road, Hpa-An, Kayin State',        DATEADD(DAY,-10, SYSUTCDATETIME()))
) AS v(FullName, Email, Phone, Gender, Address, CreatedAt)
WHERE NOT EXISTS (SELECT 1 FROM Customers c WHERE c.Email = v.Email);

/* ---------------- drivers (one per vehicle type + two extras) ---------------- */
INSERT INTO Drivers (FullName, Email, PasswordHash, PhoneNumber, NRCNumber, NRCPhotoUrl, NRCPhotoBackUrl,
                     LicenseNumber, LicensePhotoUrl, LicensePhotoBackUrl,
                     VehicleTypeID, VehiclePlateNumber, VehiclePhotoUrl, VehicleRegDocUrl, SeatCapacity,
                     ProfilePhotoUrl, KBZPayNumber, WavePayNumber, KYCStatus, IsOnline,
                     CurrentLat, CurrentLng, AverageRating, CreatedAt)
SELECT v.FullName, v.Email, @pw, v.Phone, v.NRC, N'', NULL,
       v.License, N'', NULL,
       v.VehicleTypeID, v.Plate, N'', N'', v.Seat,
       NULL, v.KBZ, v.Wave, N'Approved', v.IsOnline,
       v.Lat, v.Lng, v.Rating, v.CreatedAt
FROM (VALUES
    (N'Kyaw Soe Win',    N'kyawsoe.win@tripway.com',    N'09782001001', N'12/HPA(N)334455', N'D-1102345', 1, N'KYN-1A/1101', 1,  N'09782001001', N'09782001001', CAST(1 AS BIT), CAST(16.890500 AS DECIMAL(9,6)), CAST(97.633400 AS DECIMAL(9,6)), CAST(4.80 AS DECIMAL(3,2)), DATEADD(DAY,-100,SYSUTCDATETIME())),
    (N'Zin Min Thant',   N'zinmin.thant@tripway.com',   N'09782001002', N'12/HPA(N)445566', N'D-1102346', 2, N'KYN-2B/2202', 4,  N'09782001002', NULL,            CAST(1 AS BIT), CAST(16.885200 AS DECIMAL(9,6)), CAST(97.628100 AS DECIMAL(9,6)), CAST(4.60 AS DECIMAL(3,2)), DATEADD(DAY,-90, SYSUTCDATETIME())),
    (N'Hla Myo Aung',    N'hlamyo.aung@tripway.com',    N'09782001003', N'12/HPA(N)556677', N'D-1102347', 3, N'KYN-3C/3303', 4,  NULL,           N'09782001003',  CAST(0 AS BIT), CAST(16.892100 AS DECIMAL(9,6)), CAST(97.641200 AS DECIMAL(9,6)), CAST(4.90 AS DECIMAL(3,2)), DATEADD(DAY,-75, SYSUTCDATETIME())),
    (N'Than Htike Oo',   N'thanhtike.oo@tripway.com',   N'09782001004', N'12/HPA(N)667788', N'D-1102348', 4, N'KYN-4D/4404', 10, N'09782001004', N'09782001004', CAST(1 AS BIT), CAST(16.878800 AS DECIMAL(9,6)), CAST(97.625600 AS DECIMAL(9,6)), CAST(4.70 AS DECIMAL(3,2)), DATEADD(DAY,-60, SYSUTCDATETIME())),
    (N'Myo Min Lwin',    N'myomin.lwin@tripway.com',    N'09782001005', N'12/HPA(N)778899', N'D-1102349', 3, N'KYN-3C/5505', 4,  N'09782001005', NULL,            CAST(0 AS BIT), CAST(16.896000 AS DECIMAL(9,6)), CAST(97.637000 AS DECIMAL(9,6)), CAST(4.50 AS DECIMAL(3,2)), DATEADD(DAY,-40, SYSUTCDATETIME())),
    (N'Aung Ko Ko',      N'aungko.ko@tripway.com',      N'09782001006', N'12/HPA(N)889900', N'D-1102350', 2, N'KYN-2B/6606', 4,  NULL,           N'09782001006',  CAST(1 AS BIT), CAST(16.883300 AS DECIMAL(9,6)), CAST(97.620500 AS DECIMAL(9,6)), CAST(4.30 AS DECIMAL(3,2)), DATEADD(DAY,-25, SYSUTCDATETIME()))
) AS v(FullName, Email, Phone, NRC, License, VehicleTypeID, Plate, Seat, KBZ, Wave, IsOnline, Lat, Lng, Rating, CreatedAt)
WHERE NOT EXISTS (SELECT 1 FROM Drivers d WHERE d.Email = v.Email);

/* ---------------- hotels ---------------- */
IF NOT EXISTS (SELECT 1 FROM Hotels WHERE Name = N'Zwekapin Valley Resort & Spa')
BEGIN
    INSERT INTO Hotels (Name, Address, Phone, Email, LogoPhotoUrl, Lat, Lng, IsActive, CreatedAt) VALUES
    (N'Zwekapin Valley Resort & Spa', N'Near Mount Zwegabin, Hpa-An, Kayin State', N'058-21501', N'info@zwekapinvalley.com', NULL, CAST(16.824800 AS DECIMAL(9,6)), CAST(97.668000 AS DECIMAL(9,6)), 1, DATEADD(DAY,-200,SYSUTCDATETIME())),
    (N'Hotel Zwekabin',               N'Zwekabin Road, Hpa-An, Kayin State',        N'058-21060', N'reservation@hotelzwekabin.com', NULL, CAST(16.889200 AS DECIMAL(9,6)), CAST(97.634500 AS DECIMAL(9,6)), 1, DATEADD(DAY,-180,SYSUTCDATETIME())),
    (N'Keinnara Hpa-An',              N'Kan Thar Yar Lake, Hpa-An, Kayin State',   N'058-23456', N'stay@keinnarahpaan.com', NULL, CAST(16.880500 AS DECIMAL(9,6)), CAST(97.631800 AS DECIMAL(9,6)), 1, DATEADD(DAY,-160,SYSUTCDATETIME())),
    (N'Soe Brothers Guesthouse',       N'Thiri Mingalar Ward, Hpa-An',              N'09783001001', N'soebrothers.guesthouse@gmail.com', NULL, CAST(16.891800 AS DECIMAL(9,6)), CAST(97.636200 AS DECIMAL(9,6)), 1, DATEADD(DAY,-140,SYSUTCDATETIME())),
    (N'Than Lwin Paradise Hotel',     N'Thanlwin River Road, Hpa-An, Kayin State', N'058-22345', N'info@thanlwinparadise.com', NULL, CAST(16.894500 AS DECIMAL(9,6)), CAST(97.629000 AS DECIMAL(9,6)), 1, DATEADD(DAY,-120,SYSUTCDATETIME()));
END

/* ---------------- completed trips for real customers/drivers ---------------- */
IF NOT EXISTS (SELECT 1 FROM Trips t JOIN Customers c ON c.CustomerID = t.CustomerID WHERE c.Email LIKE N'%@gmail.com')
BEGIN
DECLARE @places TABLE (ix INT PRIMARY KEY, Name NVARCHAR(150), Lat DECIMAL(9,6), Lng DECIMAL(9,6));
INSERT INTO @places (ix, Name, Lat, Lng) VALUES
    (1, N'Hpa-An Clock Tower',          CAST(16.890560 AS DECIMAL(9,6)), CAST(97.633330 AS DECIMAL(9,6))),
    (2, N'Mount Zwegabin Base',         CAST(16.825000 AS DECIMAL(9,6)), CAST(97.667500 AS DECIMAL(9,6))),
    (3, N'Kawgun Cave',                 CAST(16.746200 AS DECIMAL(9,6)), CAST(97.651800 AS DECIMAL(9,6))),
    (4, N'Saddan Cave',                 CAST(16.656200 AS DECIMAL(9,6)), CAST(97.648200 AS DECIMAL(9,6))),
    (5, N'Kyauk Ka Lat Pagoda',         CAST(16.912400 AS DECIMAL(9,6)), CAST(97.729500 AS DECIMAL(9,6))),
    (6, N'Kan Thar Yar Lake',           CAST(16.881100 AS DECIMAL(9,6)), CAST(97.632900 AS DECIMAL(9,6))),
    (7, N'Hpa-An Morning Market',       CAST(16.888300 AS DECIMAL(9,6)), CAST(97.635900 AS DECIMAL(9,6))),
    (8, N'Thanlwin Bridge Viewpoint',   CAST(16.896800 AS DECIMAL(9,6)), CAST(97.627500 AS DECIMAL(9,6)));

;WITH rc AS (
    SELECT CustomerID, ROW_NUMBER() OVER (ORDER BY CustomerID) AS rn, COUNT(*) OVER() AS cnt
    FROM Customers WHERE Email LIKE N'%@gmail.com'
),
rd AS (
    SELECT DriverID, VehicleTypeID, ROW_NUMBER() OVER (ORDER BY DriverID) AS rn, COUNT(*) OVER() AS cnt
    FROM Drivers WHERE Email LIKE N'%@tripway.com'
),
nums AS (SELECT n FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15),(16),(17),(18),(19),(20)) AS x(n))
INSERT INTO Trips (CustomerID, DriverID, VehicleTypeID, ServiceTypeID,
                   PickupLat, PickupLng, PickupAddress,
                   DropoffLat, DropoffLng, DropoffAddress,
                   EstimatedKm, Hours, Fare, Status,
                   RequestedAt, AcceptedAt, ArrivedAt, StartedAt, CompletedAt,
                   PaymentMethod, PaymentStatus)
SELECT
    c.CustomerID, d.DriverID, d.VehicleTypeID, 1,
    pf.Lat, pf.Lng, pf.Name,
    pt.Lat, pt.Lng, pt.Name,
    km.km, NULL,
    ROUND(ISNULL(fr.PerKmRate, 1000) * km.km, 0),
    CASE WHEN nums.n % 7 = 0 THEN N'Cancelled' ELSE N'Completed' END,
    req.dt,
    CASE WHEN nums.n % 7 = 0 THEN NULL ELSE DATEADD(MINUTE, 3, req.dt) END,
    CASE WHEN nums.n % 7 = 0 THEN NULL ELSE DATEADD(MINUTE, 7, req.dt) END,
    CASE WHEN nums.n % 7 = 0 THEN NULL ELSE DATEADD(MINUTE, 10, req.dt) END,
    CASE WHEN nums.n % 7 = 0 THEN NULL ELSE DATEADD(MINUTE, 28 + (nums.n % 20), req.dt) END,
    CASE WHEN nums.n % 7 = 0 THEN NULL ELSE CHOOSE(1 + (nums.n % 3), N'Cash', N'KPay', N'WavePay') END,
    CASE WHEN nums.n % 7 = 0 THEN N'Unpaid' ELSE N'Paid' END
FROM nums
JOIN rc c ON c.rn = 1 + ((nums.n - 1) % c.cnt)
JOIN rd d ON d.rn = 1 + ((nums.n - 1) % d.cnt)
JOIN @places pf ON pf.ix = 1 + ((nums.n - 1) % 8)
JOIN @places pt ON pt.ix = 1 + ((nums.n + 2) % 8)
LEFT JOIN FareRates fr ON fr.VehicleTypeID = d.VehicleTypeID
CROSS APPLY (SELECT CAST(4 + (nums.n % 10) AS DECIMAL(8,2)) AS km) km
CROSS APPLY (SELECT DATEADD(MINUTE, -(nums.n * 720 + c.rn * 15), SYSUTCDATETIME()) AS dt) req
WHERE NOT EXISTS (
    SELECT 1 FROM Trips t
    WHERE t.CustomerID = c.CustomerID AND t.DriverID = d.DriverID
      AND CAST(t.RequestedAt AS DATE) = CAST(DATEADD(MINUTE, -(nums.n * 720 + c.rn * 15), SYSUTCDATETIME()) AS DATE)
      AND t.PickupAddress = pf.Name AND t.DropoffAddress = pt.Name
);
END

/* ---------------- payments for completed paid trips (seeded ones) ---------------- */
INSERT INTO Payments (TripID, Amount, Method, Status, PaidAt)
SELECT t.TripID, t.Fare, t.PaymentMethod, N'Completed', t.CompletedAt
FROM Trips t
JOIN Customers c ON c.CustomerID = t.CustomerID
WHERE c.Email LIKE N'%@gmail.com'
  AND t.Status = N'Completed' AND t.PaymentStatus = N'Paid'
  AND NOT EXISTS (SELECT 1 FROM Payments p WHERE p.TripID = t.TripID);

/* ---------------- ratings for some completed trips ---------------- */
INSERT INTO Ratings (TripID, CustomerID, DriverID, Score, Comment, CreatedAt)
SELECT t.TripID, t.CustomerID, t.DriverID,
       (3 + (t.TripID % 3)),
       CASE (t.TripID % 5)
            WHEN 0 THEN N'Very safe driving and friendly driver.'
            WHEN 1 THEN N'On time and the car was clean.'
            WHEN 2 THEN N'Good ride, fair price.'
            WHEN 3 THEN N'Helpful driver, knew the route well.'
            ELSE N'Smooth trip, would book again.' END,
       DATEADD(MINUTE, 20, t.CompletedAt)
FROM Trips t
JOIN Customers c ON c.CustomerID = t.CustomerID
WHERE c.Email LIKE N'%@gmail.com'
  AND t.Status = N'Completed' AND t.DriverID IS NOT NULL
  AND t.TripID % 2 = 0
  AND NOT EXISTS (SELECT 1 FROM Ratings r WHERE r.TripID = t.TripID);

/* sync driver averages from ratings */
UPDATE d SET AverageRating = r.avgScore
FROM Drivers d
JOIN (SELECT DriverID, CAST(AVG(CAST(Score AS DECIMAL(3,2))) AS DECIMAL(3,2)) AS avgScore
      FROM Ratings GROUP BY DriverID) r ON r.DriverID = d.DriverID;

/* ---------------- students ---------------- */
IF NOT EXISTS (SELECT 1 FROM Students WHERE Email = N'mgmg.graduated@school.mm')
BEGIN
    INSERT INTO Students (FullName, PhoneNumber, Email, SchoolName, Grade, Category, CategoryDate, Notes, CreatedAt, UpdatedAt) VALUES
    (N'Mg Mg Kyaw',      N'09784001001', N'mgmg.graduated@school.mm',      N'No.(1) Basic Education High School, Hpa-An',  N'Grade 11', N'Graduated',         '2025-03-15', N'Graduated with distinction in Mathematics.', SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Hla Hla Win',     N'09784001002', N'hlahla.graduated@school.mm',    N'No.(2) Basic Education High School, Hpa-An',  N'Grade 11', N'Graduated',         '2025-03-15', N'Now studying at Hpa-An University.',         SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Soe Paing',       N'09784001003', N'soepaing.graduated@school.mm',  N'Hpa-An University (Graduate)',                N'B.Sc',     N'Graduated',         '2024-12-20', N'Computer Science graduate.',                 SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Khin Su Wai',     N'09784001004', N'khinsuwai.transferred@school.mm', N'No.(3) Basic Education High School, Hpa-An',N'Grade 9',  N'Transferred',       '2025-06-01', N'Transferred to Yangon with family.',         SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Aung Pyae Phyo',  N'09784001005', N'aungpyae.transferred@school.mm',  N'No.(1) Basic Education High School, Hpa-An',N'Grade 8',  N'Transferred',       '2025-09-10', N'Transferred to Mawlamyine.',                 SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Nandar Hlaing',   N'09784001006', N'nandar.current@school.mm',      N'No.(1) Basic Education High School, Hpa-An',  N'Grade 10', N'CurrentlyStudying', '2024-06-01', N'Class representative.',                      SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Ye Yint Aung',    N'09784001007', N'yeyint.current@school.mm',      N'No.(2) Basic Education High School, Hpa-An',  N'Grade 9',  N'CurrentlyStudying', '2024-06-01', NULL,                                          SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Su Su Htwe',      N'09784001008', N'susu.current@school.mm',        N'No.(3) Basic Education High School, Hpa-An',  N'Grade 7',  N'CurrentlyStudying', '2025-06-01', N'New student this year.',                     SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Phyo Wai',        N'09784001009', N'phyowai.current@school.mm',     N'Hpa-An Technological University',             N'1st Year', N'CurrentlyStudying', '2025-12-01', N'Engineering major.',                         SYSUTCDATETIME(), SYSUTCDATETIME()),
    (N'Thin Thin Nwe',   N'09784001010', N'thinthin.current@school.mm',    N'Hpa-An University',                           N'2nd Year', N'CurrentlyStudying', '2024-12-01', N'English major.',                             SYSUTCDATETIME(), SYSUTCDATETIME());
END

/* ---------------- direct chat (support) sample threads ---------------- */
DECLARE @custChat INT = (SELECT TOP 1 CustomerID FROM Customers WHERE Email = N'minkhant.oo@gmail.com');
IF @custChat IS NOT NULL AND NOT EXISTS (SELECT 1 FROM DirectChatConversations WHERE CustomerID = @custChat)
BEGIN
    INSERT INTO DirectChatConversations (CustomerID, DriverID, CreatedAt, LastMessageAt)
    VALUES (@custChat, NULL, DATEADD(DAY,-3,SYSUTCDATETIME()), DATEADD(DAY,-2,SYSUTCDATETIME()));
    DECLARE @conv1 BIGINT = SCOPE_IDENTITY();
    INSERT INTO DirectChatMessages (ConversationID, SenderRole, SenderID, MessageText, PhotoUrl, SentAt, ReadAt) VALUES
    (@conv1, N'Customer', @custChat, N'Hello, I left my umbrella in a car yesterday. Can you help?', NULL, DATEADD(DAY,-3,SYSUTCDATETIME()), DATEADD(DAY,-3,SYSUTCDATETIME())),
    (@conv1, N'Admin',    1,         N'Hi Min Khant, sure. Please share the trip date and driver name and we will check.', NULL, DATEADD(DAY,-3,SYSUTCDATETIME()), DATEADD(DAY,-2,SYSUTCDATETIME())),
    (@conv1, N'Customer', @custChat, N'It was on Dec 28 around 3pm with driver Kyaw Soe Win.', NULL, DATEADD(DAY,-2,SYSUTCDATETIME()), NULL);
END

DECLARE @drvChat INT = (SELECT TOP 1 DriverID FROM Drivers WHERE Email = N'kyawsoe.win@tripway.com');
IF @drvChat IS NOT NULL AND NOT EXISTS (SELECT 1 FROM DirectChatConversations WHERE DriverID = @drvChat)
BEGIN
    INSERT INTO DirectChatConversations (CustomerID, DriverID, CreatedAt, LastMessageAt)
    VALUES (NULL, @drvChat, DATEADD(DAY,-5,SYSUTCDATETIME()), DATEADD(DAY,-4,SYSUTCDATETIME()));
    DECLARE @conv2 BIGINT = SCOPE_IDENTITY();
    INSERT INTO DirectChatMessages (ConversationID, SenderRole, SenderID, MessageText, PhotoUrl, SentAt, ReadAt) VALUES
    (@conv2, N'Driver', @drvChat, N'Hi admin, when will my commission for this month be settled?', NULL, DATEADD(DAY,-5,SYSUTCDATETIME()), DATEADD(DAY,-5,SYSUTCDATETIME())),
    (@conv2, N'Admin',  1,        N'Hi Kyaw Soe, commissions are settled at month end. You can track it in My Commission.', NULL, DATEADD(DAY,-4,SYSUTCDATETIME()), DATEADD(DAY,-4,SYSUTCDATETIME()));
END

PRINT 'Upgrade 23 applied: real seed data inserted (password for customers/drivers = asdffdsa1).';
GO
