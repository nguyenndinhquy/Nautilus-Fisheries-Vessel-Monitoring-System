import { PrismaClient, UserRole, VesselStatus, TripStatus, ApprovalStatus, CertificateStatus, SyncStatus, QueueStatus } from '@prisma/client';
import * as bcrypt from 'bcrypt';

const prisma = new PrismaClient();

async function main() {
  console.log('🌱 Starting seed...');

  // Clear existing data
  console.log('🗑️  Clearing existing data...');
  await prisma.fishingLog.deleteMany();
  await prisma.crewAssignment.deleteMany();
  await prisma.crewCertificate.deleteMany();
  await prisma.crew.deleteMany();
  await prisma.vMSData.deleteMany();
  await prisma.certificate.deleteMany();
  await prisma.vesselCaptainAssignment.deleteMany();
  await prisma.trip.deleteMany();
  await prisma.vessel.deleteMany();
  await prisma.species.deleteMany();
  await prisma.user.deleteMany();

  // ============================================================
  // 1. CREATE USERS
  // ============================================================
  console.log('👥 Creating users...');

  const users = await Promise.all([
    prisma.user.create({
      data: {
        id: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89',
        username: 'captain_nam',
        passwordHash: await bcrypt.hash('Captain@123', 11),
        email: 'nam.nguyen@fishingco.vn',
        phone: '0904567890',
        role: UserRole.captain,
        isActive: true,
        lastLogin: new Date('2025-11-27T10:56:12.512+07:00'),
        createdAt: new Date('2025-11-26T17:36:04.047+07:00'),
        updatedAt: new Date('2025-11-27T10:56:12.513+07:00'),
      },
    }),
    prisma.user.create({
      data: {
        id: '59315189-7d88-4fea-8473-f990a30cfc5d',
        username: 'fisher04',
        passwordHash: await bcrypt.hash('Fisher@123', 11),
        email: 'test@example.com',
        phone: '0912385678',
        role: UserRole.government,
        isActive: true,
        lastLogin: new Date('2025-11-16T13:46:22.586+07:00'),
        createdAt: new Date('2025-11-11T15:03:17.209+07:00'),
        updatedAt: new Date('2025-11-16T13:46:22.587+07:00'),
      },
    }),
    prisma.user.create({
      data: {
        id: '05eeb914-a277-4360-a809-e1cdddcbd48f',
        username: 'admin_user',
        passwordHash: await bcrypt.hash('Admin@123', 11),
        email: 'admin@fvmms.gov.vn',
        phone: '0901234567',
        role: UserRole.admin,
        isActive: true,
        createdAt: new Date('2025-11-26T16:24:01.676+07:00'),
        updatedAt: new Date('2025-11-26T16:24:01.691+07:00'),
      },
    }),
    prisma.user.create({
      data: {
        id: '304e3fe5-ca48-4eff-be80-4acb2f37766b',
        username: 'fisher01',
        passwordHash: await bcrypt.hash('Fisher@123', 10),
        email: 'fisher01@example.com',
        phone: '0912345678',
        role: UserRole.fisherman,
        isActive: true,
        lastLogin: new Date('2025-11-26T14:59:47.792+07:00'),
        createdAt: new Date('2025-10-03T10:46:23.430+07:00'),
        updatedAt: new Date('2025-11-26T14:59:47.793+07:00'),
      },
    }),
    prisma.user.create({
      data: {
        id: '16a86bff-c202-4ea3-b847-ea0d0c9c7558',
        username: 'gov_official',
        passwordHash: await bcrypt.hash('Gov@123', 11),
        email: 'official@fvmms.gov.vn',
        phone: '0902345678',
        role: UserRole.government,
        isActive: true,
        lastLogin: new Date('2025-11-27T10:53:31.792+07:00'),
        createdAt: new Date('2025-11-26T16:24:45.112+07:00'),
        updatedAt: new Date('2025-11-27T10:53:31.794+07:00'),
      },
    }),
    prisma.user.create({
      data: {
        id: '1d7dfc90-9767-47b2-94d0-897f2e5d8333',
        username: 'fleet_owner_01',
        passwordHash: await bcrypt.hash('Owner@123', 11),
        email: 'owner01@fishingco.vn',
        phone: '0903456789',
        role: UserRole.fleet_owner,
        isActive: true,
        lastLogin: new Date('2025-11-27T10:54:39.185+07:00'),
        createdAt: new Date('2025-11-26T16:25:15.508+07:00'),
        updatedAt: new Date('2025-11-27T10:54:39.186+07:00'),
      },
    }),
    prisma.user.create({
      data: {
        username: 'crew_hung',
        fullName: 'Phan Văn Hùng',
        passwordHash: await bcrypt.hash('Crew@123', 11),
        role: UserRole.fisherman,
        isActive: true,
        createdAt: new Date('2025-11-26T16:00:00.000+07:00'),
        updatedAt: new Date('2025-11-26T16:00:00.000+07:00'),
      },
    }),
    prisma.user.create({
      data: {
        username: 'crew_tuan',
        fullName: 'Lê Minh Tuấn',
        passwordHash: await bcrypt.hash('Crew@123', 11),
        role: UserRole.fisherman,
        isActive: true,
        createdAt: new Date('2025-11-26T16:00:00.000+07:00'),
        updatedAt: new Date('2025-11-26T16:00:00.000+07:00'),
      },
    }),
  ]);

  console.log(`✅ Created ${users.length} users`);

  // ============================================================
  // 2. CREATE SPECIES
  // ============================================================
  console.log('🐟 Creating species...');

  const species = await Promise.all([
    prisma.species.create({
      data: {
        code: 'TUN',
        speciesName: 'Cá ngừ',
        scientificName: 'Thunnus spp.',
        category: 'Pelagic',
      },
    }),
    prisma.species.create({
      data: {
        code: 'SQD',
        speciesName: 'Mực ống',
        scientificName: 'Loligo spp.',
        category: 'Cephalopod',
      },
    }),
    prisma.species.create({
      data: {
        code: 'SHR',
        speciesName: 'Tôm',
        scientificName: 'Penaeus spp.',
        category: 'Crustacean',
      },
    }),
    prisma.species.create({
      data: {
        code: 'MAC',
        speciesName: 'Cá thu',
        scientificName: 'Scomber spp.',
        category: 'Pelagic',
      },
    }),
    prisma.species.create({
      data: {
        code: 'SNP',
        speciesName: 'Cá hồng',
        scientificName: 'Lutjanus spp.',
        category: 'Demersal',
      },
    }),
  ]);

  console.log(`✅ Created ${species.length} species`);

  // ============================================================
  // 3. CREATE VESSELS
  // ============================================================
  console.log('🚢 Creating vessels...');

  const vessels = await Promise.all([
    prisma.vessel.create({
      data: {
        vesselCode: 'VN-DN-12345',
        vesselName: 'Ngư Dân 01',
        ownerId: '1d7dfc90-9767-47b2-94d0-897f2e5d8333', // fleet_owner_01
        vesselType: 'Trawler',
        lengthMeters: 24.5,
        grossTonnage: 150.75,
        enginePowerHp: 450,
        buildYear: 2018,
        registrationPort: 'Đà Nẵng',
        imoNumber: 'IMO1234567',
        vmsDeviceId: 'VMS-DN-001',
        status: VesselStatus.active,
      },
    }),
    prisma.vessel.create({
      data: {
        vesselCode: 'VN-QN-67890',
        vesselName: 'Hải Phong 02',
        ownerId: '1d7dfc90-9767-47b2-94d0-897f2e5d8333', // fleet_owner_01
        vesselType: 'Longliner',
        lengthMeters: 18.3,
        grossTonnage: 85.50,
        enginePowerHp: 280,
        buildYear: 2020,
        registrationPort: 'Quảng Ngãi',
        vmsDeviceId: 'VMS-QN-001',
        status: VesselStatus.active,
      },
    }),
    prisma.vessel.create({
      data: {
        vesselCode: 'VN-NTR-11111',
        vesselName: 'Biển Đông 03',
        ownerId: '1d7dfc90-9767-47b2-94d0-897f2e5d8333', // fleet_owner_01
        vesselType: 'Purse Seiner',
        lengthMeters: 32.0,
        grossTonnage: 250.00,
        enginePowerHp: 650,
        buildYear: 2015,
        registrationPort: 'Nha Trang',
        vmsDeviceId: 'VMS-NTR-001',
        status: VesselStatus.maintenance,
      },
    }),
  ]);

  console.log(`✅ Created ${vessels.length} vessels`);

  // ============================================================
  // 4. CREATE VESSEL CAPTAIN ASSIGNMENTS
  // ============================================================
  console.log('👨‍✈️ Creating captain assignments...');

  const captainAssignments = await Promise.all([
    prisma.vesselCaptainAssignment.create({
      data: {
        vesselId: vessels[0].id,
        captainId: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
        joinDate: new Date('2025-01-15'),
        isActive: true,
        assignedBy: '1d7dfc90-9767-47b2-94d0-897f2e5d8333', // fleet_owner_01
        notes: 'Thuyền trưởng chính, kinh nghiệm 10 năm',
      },
    }),
  ]);

  console.log(`✅ Created ${captainAssignments.length} captain assignments`);

  // ============================================================
  // 5. CREATE CERTIFICATES
  // ============================================================
  console.log('📜 Creating certificates...');

  const certificates = await Promise.all([
    prisma.certificate.create({
      data: {
        vesselId: vessels[0].id,
        certificateType: 'Fishing License',
        certificateNumber: 'FL-DN-2024-001',
        issueDate: new Date('2024-01-01'),
        expiryDate: new Date('2025-12-31'),
        issuingAuthority: 'Sở Nông nghiệp & Phát triển Nông thôn Đà Nẵng',
        status: CertificateStatus.valid,
      },
    }),
    prisma.certificate.create({
      data: {
        vesselId: vessels[0].id,
        certificateType: 'Safety Certificate',
        certificateNumber: 'SC-DN-2024-001',
        issueDate: new Date('2024-03-15'),
        expiryDate: new Date('2026-03-14'),
        issuingAuthority: 'Vietnam Register',
        status: CertificateStatus.valid,
      },
    }),
    prisma.certificate.create({
      data: {
        vesselId: vessels[1].id,
        certificateType: 'Fishing License',
        certificateNumber: 'FL-QN-2024-002',
        issueDate: new Date('2024-02-01'),
        expiryDate: new Date('2025-12-31'),
        issuingAuthority: 'Sở Nông nghiệp & Phát triển Nông thôn Quảng Ngãi',
        status: CertificateStatus.valid,
      },
    }),
    prisma.certificate.create({
      data: {
        vesselId: vessels[2].id,
        certificateType: 'Fishing License',
        certificateNumber: 'FL-NTR-2023-003',
        issueDate: new Date('2023-01-01'),
        expiryDate: new Date('2024-12-31'),
        issuingAuthority: 'Sở Nông nghiệp & Phát triển Nông thôn Khánh Hòa',
        status: CertificateStatus.expired,
      },
    }),
    prisma.certificate.create({
      data: {
        vesselId: vessels[0].id,
        certificateType: 'Food Safety Certificate',
        certificateNumber: 'FSC-DN-2024-001',
        issueDate: new Date('2024-01-10'),
        expiryDate: new Date('2025-01-10'),
        issuingAuthority: 'Chi cục Quản lý Chất lượng Nông Lâm sản và Thủy sản',
        status: CertificateStatus.valid,
      },
    }),
    prisma.certificate.create({
      data: {
        vesselId: vessels[0].id,
        certificateType: 'Vessel Registration',
        certificateNumber: 'VR-DN-2020-001',
        issueDate: new Date('2020-01-01'),
        expiryDate: new Date('2025-01-01'), // Expired for testing
        issuingAuthority: 'Chi cục Thủy sản Đà Nẵng',
        status: CertificateStatus.expired,
      },
    }),
  ]);

  console.log(`✅ Created ${certificates.length} certificates`);

  // ============================================================
  // 5.1. CREATE DOCUMENTS
  // ============================================================
  console.log('📄 Creating documents...');

  const documents = await Promise.all([
    prisma.document.create({
      data: {
        vesselId: vessels[0].id,
        documentType: 'Crew List',
        documentNumber: 'CL-2025-001',
        fileUrl: 'https://example.com/documents/crew-list-001.pdf',
        fileName: 'danh_sach_thuyen_vien_01.pdf',
        submittedBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
        status: 'approved',
        reviewedBy: '16a86bff-c202-4ea3-b847-ea0d0c9c7558', // gov_official
        reviewedAt: new Date('2025-11-20T10:00:00+07:00'),
      },
    }),
    prisma.document.create({
      data: {
        vesselId: vessels[0].id,
        documentType: 'Insurance',
        documentNumber: 'INS-2025-001',
        fileUrl: 'https://example.com/documents/insurance-001.pdf',
        fileName: 'bao_hiem_tau_ca.pdf',
        submittedBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
        status: 'pending',
      },
    }),
  ]);

  console.log(`✅ Created ${documents.length} documents`);

  // ============================================================
  // 6. CREATE CREW
  // ============================================================
  console.log('👷 Creating crew members...');

  const crew = await Promise.all([
    prisma.crew.create({
      data: {
        fullName: 'Nguyễn Văn An',
        citizenId: '079123456789',
        dateOfBirth: new Date('1985-05-15'),
        phone: '0905123456',
        address: '123 Đường Hải Phòng, Đà Nẵng',
        roleOnVessel: 'Chief Engineer',
        certificationNumber: 'ENG-2020-001',
      },
    }),
    prisma.crew.create({
      data: {
        fullName: 'Trần Văn Bình',
        citizenId: '079234567890',
        dateOfBirth: new Date('1990-08-20'),
        phone: '0905234567',
        address: '456 Đường Lê Duẩn, Đà Nẵng',
        roleOnVessel: 'First Mate',
        certificationNumber: 'MATE-2021-005',
      },
    }),
    prisma.crew.create({
      data: {
        fullName: 'Lê Thị Cúc',
        citizenId: '079345678901',
        dateOfBirth: new Date('1992-03-10'),
        phone: '0905345678',
        address: '789 Đường Nguyễn Văn Linh, Đà Nẵng',
        roleOnVessel: 'Deck Hand',
      },
    }),
    prisma.crew.create({
      data: {
        fullName: 'Phạm Văn Dũng',
        citizenId: '084123456789',
        dateOfBirth: new Date('1988-11-25'),
        phone: '0906123456',
        address: '321 Đường Trần Phú, Quảng Ngãi',
        roleOnVessel: 'Engineer',
        certificationNumber: 'ENG-2019-012',
      },
    }),
  ]);

  console.log(`✅ Created ${crew.length} crew members`);

  // ============================================================
  // 7. CREATE CREW CERTIFICATES
  // ============================================================
  console.log('📋 Creating crew certificates...');

  const crewCertificates = await Promise.all([
    prisma.crewCertificate.create({
      data: {
        crewId: crew[0].id,
        certificateType: 'Marine Engineer License',
        certificateNumber: 'MEL-2020-001',
        issueDate: new Date('2020-06-01'),
        expiryDate: new Date('2025-06-01'),
        issuingAuthority: 'Vietnam Maritime Administration',
        status: CertificateStatus.valid,
      },
    }),
    prisma.crewCertificate.create({
      data: {
        crewId: crew[1].id,
        certificateType: 'Deck Officer Certificate',
        certificateNumber: 'DOC-2021-005',
        issueDate: new Date('2021-03-15'),
        expiryDate: new Date('2026-03-15'),
        issuingAuthority: 'Vietnam Maritime Administration',
        status: CertificateStatus.valid,
      },
    }),
    prisma.crewCertificate.create({
      data: {
        crewId: crew[3].id,
        certificateType: 'Marine Engineer License',
        certificateNumber: 'MEL-2019-012',
        issueDate: new Date('2019-08-10'),
        expiryDate: new Date('2024-08-10'),
        issuingAuthority: 'Vietnam Maritime Administration',
        status: CertificateStatus.expired,
      },
    }),
  ]);

  console.log(`✅ Created ${crewCertificates.length} crew certificates`);

  // ============================================================
  // 8. CREATE TRIPS
  // ============================================================
  console.log('⛵ Creating trips...');

  const trips = await Promise.all([
    prisma.trip.create({
      data: {
        vesselId: vessels[0].id,
        tripCode: 'TRIP-DN-2025-001',
        departurePort: 'Đà Nẵng',
        departureTime: new Date('2025-11-20T06:00:00+07:00'),
        expectedReturnTime: new Date('2025-11-25T18:00:00+07:00'),
        actualReturnTime: new Date('2025-11-24T16:30:00+07:00'),
        tripStatus: TripStatus.completed,
        approvalStatus: ApprovalStatus.approved,
        approvedBy: '16a86bff-c202-4ea3-b847-ea0d0c9c7558', // gov_official
        approvalNotes: 'Approved - All documents verified',
      },
    }),
    prisma.trip.create({
      data: {
        vesselId: vessels[0].id,
        tripCode: 'TRIP-DN-2025-002',
        departurePort: 'Đà Nẵng',
        departureTime: new Date('2025-11-26T05:30:00+07:00'),
        expectedReturnTime: new Date('2025-12-02T17:00:00+07:00'),
        tripStatus: TripStatus.in_progress,
        approvalStatus: ApprovalStatus.approved,
        approvedBy: '16a86bff-c202-4ea3-b847-ea0d0c9c7558', // gov_official
        approvalNotes: 'Approved for 7-day fishing trip',
      },
    }),
    prisma.trip.create({
      data: {
        vesselId: vessels[1].id,
        tripCode: 'TRIP-QN-2025-001',
        departurePort: 'Quảng Ngãi',
        departureTime: new Date('2025-11-28T06:00:00+07:00'),
        expectedReturnTime: new Date('2025-12-05T18:00:00+07:00'),
        tripStatus: TripStatus.planned,
        approvalStatus: ApprovalStatus.pending,
      },
    }),
    // Additional trips for comprehensive testing (matching SQL script)
    prisma.trip.create({
      data: {
        vesselId: vessels[0].id,
        tripCode: 'TR-2025-10-001',
        departurePort: 'Cảng Đà Nẵng',
        departureTime: new Date(new Date().setDate(new Date().getDate() - 30)),
        expectedReturnTime: new Date(new Date().setDate(new Date().getDate() - 25)),
        actualReturnTime: new Date(new Date().setDate(new Date().getDate() - 25)),
        tripStatus: TripStatus.completed,
        approvalStatus: ApprovalStatus.approved,
        approvedBy: '16a86bff-c202-4ea3-b847-ea0d0c9c7558', // gov_official
        approvalNotes: 'Completed successfully with good catch',
      },
    }),
    prisma.trip.create({
      data: {
        vesselId: vessels[0].id,
        tripCode: 'TR-2025-12-005',
        departurePort: 'Cảng Sa Kỳ',
        departureTime: new Date(new Date().setDate(new Date().getDate() - 2)),
        expectedReturnTime: new Date(new Date().setDate(new Date().getDate() + 5)),
        tripStatus: TripStatus.in_progress,
        approvalStatus: ApprovalStatus.approved,
        approvedBy: '16a86bff-c202-4ea3-b847-ea0d0c9c7558', // gov_official
        approvalNotes: 'Approved for 7-day fishing trip',
      },
    }),
    prisma.trip.create({
      data: {
        vesselId: vessels[0].id,
        tripCode: 'TR-2026-01-001',
        departurePort: 'Cảng Quy Nhơn',
        departureTime: new Date(new Date().setDate(new Date().getDate() + 10)),
        expectedReturnTime: new Date(new Date().setDate(new Date().getDate() + 20)),
        tripStatus: TripStatus.planned,
        approvalStatus: ApprovalStatus.pending,
      },
    }),
  ]);

  console.log(`✅ Created ${trips.length} trips`);

  // ============================================================
  // 9. CREATE CREW ASSIGNMENTS
  // ============================================================
  console.log('🔗 Creating crew assignments...');

  const crewAssignments = await Promise.all([
    prisma.crewAssignment.create({
      data: {
        tripId: trips[0].id,
        crewId: crew[0].id,
        role: 'Chief Engineer',
        joinDate: new Date('2025-11-20'),
        leaveDate: new Date('2025-11-24'),
      },
    }),
    prisma.crewAssignment.create({
      data: {
        tripId: trips[0].id,
        crewId: crew[1].id,
        role: 'First Mate',
        joinDate: new Date('2025-11-20'),
        leaveDate: new Date('2025-11-24'),
      },
    }),
    prisma.crewAssignment.create({
      data: {
        tripId: trips[0].id,
        crewId: crew[2].id,
        role: 'Deck Hand',
        joinDate: new Date('2025-11-20'),
        leaveDate: new Date('2025-11-24'),
      },
    }),
    prisma.crewAssignment.create({
      data: {
        tripId: trips[1].id,
        crewId: crew[0].id,
        role: 'Chief Engineer',
        joinDate: new Date('2025-11-26'),
      },
    }),
    prisma.crewAssignment.create({
      data: {
        tripId: trips[1].id,
        crewId: crew[1].id,
        role: 'First Mate',
        joinDate: new Date('2025-11-26'),
      },
    }),
  ]);

  console.log(`✅ Created ${crewAssignments.length} crew assignments`);

  // ============================================================
  // 10. CREATE FISHING LOGS
  // ============================================================
  console.log('📝 Creating fishing logs...');

  const fishingLogs = await Promise.all([
    prisma.fishingLog.create({
      data: {
        tripId: trips[0].id,
        logTime: new Date('2025-11-21T08:30:00+07:00'),
        latitude: 16.0544,
        longitude: 108.2022,
        geom: 'POINT(108.2022 16.0544)',
        gpsAccuracyMeters: 5.2,
        speciesCode: 'TUN',
        catchWeightKg: 125.5,
        fishingMethod: 'Longlining',
        depthMeters: 145,
        waterTemperatureC: 27.5,
        notes: 'Good fishing area, large tuna caught',
        syncStatus: QueueStatus.synced,
        clientTimestamp: new Date('2025-11-21T08:30:00+07:00'),
        createdBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
      },
    }),
    prisma.fishingLog.create({
      data: {
        tripId: trips[0].id,
        logTime: new Date('2025-11-21T14:15:00+07:00'),
        latitude: 16.1234,
        longitude: 108.3456,
        geom: 'POINT(108.3456 16.1234)',
        gpsAccuracyMeters: 4.8,
        speciesCode: 'MAC',
        catchWeightKg: 85.3,
        fishingMethod: 'Trawling',
        depthMeters: 98,
        waterTemperatureC: 26.8,
        syncStatus: QueueStatus.synced,
        clientTimestamp: new Date('2025-11-21T14:15:00+07:00'),
        createdBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
      },
    }),
    prisma.fishingLog.create({
      data: {
        tripId: trips[0].id,
        logTime: new Date('2025-11-22T10:00:00+07:00'),
        latitude: 16.2345,
        longitude: 108.4567,
        geom: 'POINT(108.4567 16.2345)',
        gpsAccuracyMeters: 6.1,
        speciesCode: 'SQD',
        catchWeightKg: 215.0,
        fishingMethod: 'Jigging',
        depthMeters: 220,
        waterTemperatureC: 25.2,
        notes: 'Night fishing - excellent squid catch',
        syncStatus: QueueStatus.synced,
        clientTimestamp: new Date('2025-11-22T10:00:00+07:00'),
        createdBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
      },
    }),
    prisma.fishingLog.create({
      data: {
        tripId: trips[1].id,
        logTime: new Date('2025-11-26T09:45:00+07:00'),
        latitude: 16.0987,
        longitude: 108.2543,
        geom: 'POINT(108.2543 16.0987)',
        gpsAccuracyMeters: 5.5,
        speciesCode: 'SHR',
        catchWeightKg: 45.8,
        fishingMethod: 'Trawling',
        depthMeters: 65,
        waterTemperatureC: 28.1,
        syncStatus: QueueStatus.pending,
        clientTimestamp: new Date('2025-11-26T09:45:00+07:00'),
        createdBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
      },
    }),
    // Fishing logs for additional trips
    prisma.fishingLog.create({
      data: {
        tripId: trips[3].id, // TR-2025-10-001 (completed trip)
        logTime: new Date(new Date().setDate(new Date().getDate() - 28)),
        latitude: 15.5,
        longitude: 111.0,
        geom: 'POINT(111.0 15.5)',
        gpsAccuracyMeters: 4.5,
        speciesCode: 'MAC',
        catchWeightKg: 200.0,
        fishingMethod: 'Trawling',
        depthMeters: 85,
        waterTemperatureC: 26.5,
        syncStatus: QueueStatus.synced,
        clientTimestamp: new Date(new Date().setDate(new Date().getDate() - 28)),
        createdBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
      },
    }),
    prisma.fishingLog.create({
      data: {
        tripId: trips[4].id, // TR-2025-12-005 (active trip)
        logTime: new Date(new Date().setDate(new Date().getDate() - 1)),
        latitude: 16.5,
        longitude: 112.1,
        geom: 'POINT(112.1 16.5)',
        gpsAccuracyMeters: 5.0,
        speciesCode: 'TUN',
        catchWeightKg: 150.5,
        fishingMethod: 'Longlining',
        depthMeters: 120,
        waterTemperatureC: 27.0,
        syncStatus: QueueStatus.synced,
        clientTimestamp: new Date(new Date().setDate(new Date().getDate() - 1)),
        createdBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
      },
    }),
    prisma.fishingLog.create({
      data: {
        tripId: trips[4].id, // TR-2025-12-005 (active trip)
        logTime: new Date(new Date().setHours(new Date().getHours() - 12)),
        latitude: 16.6,
        longitude: 112.2,
        geom: 'POINT(112.2 16.6)',
        gpsAccuracyMeters: 4.8,
        speciesCode: 'SQD',
        catchWeightKg: 80.0,
        fishingMethod: 'Jigging',
        depthMeters: 95,
        waterTemperatureC: 26.8,
        syncStatus: QueueStatus.synced,
        clientTimestamp: new Date(new Date().setHours(new Date().getHours() - 12)),
        createdBy: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
      },
    }),
  ]);

  console.log(`✅ Created ${fishingLogs.length} fishing logs`);

  // ============================================================
  // 11. CREATE VMS DATA
  // ============================================================
  console.log('📡 Creating VMS data...');

  const vmsDataPoints = [];
  const baseTime = new Date('2025-11-26T06:00:00+07:00');
  
  // Generate VMS data for current trip (every 30 minutes for 5 hours)
  for (let i = 0; i < 10; i++) {
    const timestamp = new Date(baseTime.getTime() + i * 30 * 60 * 1000);
    const lat = 16.0544 + (Math.random() - 0.5) * 0.1;
    const lon = 108.2022 + (Math.random() - 0.5) * 0.1;
    
    vmsDataPoints.push(
      prisma.vMSData.create({
        data: {
          vesselId: vessels[0].id,
          tripId: trips[1].id,
          timestamp: timestamp,
          latitude: lat,
          longitude: lon,
          geom: `POINT(${lon} ${lat})`,
          gpsAccuracyMeters: 3.5 + Math.random() * 2,
          speedKnots: 5.5 + Math.random() * 3,
          headingDegrees: Math.floor(Math.random() * 360),
          signalQuality: 80 + Math.floor(Math.random() * 20),
        },
      })
    );
  }

  const vmsData = await Promise.all(vmsDataPoints);
  console.log(`✅ Created ${vmsData.length} VMS data points`);

  // ============================================================
  // 12. CREATE NOTIFICATIONS
  // ============================================================
  console.log('🔔 Creating notifications...');

  const notifications = await Promise.all([
    prisma.notification.create({
      data: {
        userId: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
        notificationType: 'trip_approval',
        title: 'Phê duyệt chuyến đi',
        body: 'Chuyến đi TR-2025-12-005 đã được phê duyệt.',
        deliveryStatus: 'sent',
        sentAt: new Date(new Date().setDate(new Date().getDate() - 3)),
      },
    }),
    prisma.notification.create({
      data: {
        userId: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
        notificationType: 'weather',
        title: 'Cảnh báo thời tiết',
        body: 'Bão số 3 đang di chuyển gần khu vực khai thác. Vui lòng theo dõi cập nhật.',
        deliveryStatus: 'sent',
        sentAt: new Date(new Date().setHours(new Date().getHours() - 1)),
      },
    }),
    prisma.notification.create({
      data: {
        userId: 'f1ae71ed-fc44-47e3-9ce0-9850257f0d89', // captain_nam
        notificationType: 'document_expiry',
        title: 'Giấy tờ sắp hết hạn',
        body: 'Giấy chứng nhận đăng kiểm sẽ hết hạn trong 30 ngày.',
        deliveryStatus: 'pending',
        sentAt: new Date(),
      },
    }),
  ]);

  console.log(`✅ Created ${notifications.length} notifications`);

  // ============================================================
  // SUMMARY
  // ============================================================
  console.log('\n🎉 Seed completed successfully!');
  console.log('═══════════════════════════════════════');
  console.log(`👥 Users: ${users.length}`);
  console.log(`🐟 Species: ${species.length}`);
  console.log(`🚢 Vessels: ${vessels.length}`);
  console.log(`👨‍✈️ Captain Assignments: ${captainAssignments.length}`);
  console.log(`📜 Vessel Certificates: ${certificates.length}`);
  console.log(`👷 Crew Members: ${crew.length}`);
  console.log(`📋 Crew Certificates: ${crewCertificates.length}`);
  console.log(`⛵ Trips: ${trips.length}`);
  console.log(`🔗 Crew Assignments: ${crewAssignments.length}`);
  console.log(`📝 Fishing Logs: ${fishingLogs.length}`);
  console.log(`📡 VMS Data Points: ${vmsData.length}`);
  console.log(`🔔 Notifications: ${notifications.length}`);
  console.log('═══════════════════════════════════════');
  console.log('\n📋 Test Credentials:');
  console.log('─────────────────────────────────────');
  console.log('Admin:');
  console.log('  Username: admin_user');
  console.log('  Password: Admin@123');
  console.log('');
  console.log('Government Official:');
  console.log('  Username: gov_official');
  console.log('  Password: Gov@123');
  console.log('');
  console.log('Fleet Owner:');
  console.log('  Username: fleet_owner_01');
  console.log('  Password: Owner@123');
  console.log('');
  console.log('Captain:');
  console.log('  Username: captain_nam');
  console.log('  Password: Captain@123');
  console.log('');
  console.log('Fisherman:');
  console.log('  Username: fisher01');
  console.log('  Password: Fisher@123');
  console.log('');
  console.log('Crew Members:');
  console.log('  Username: crew_hung / crew_tuan');
  console.log('  Password: Crew@123');
  console.log('─────────────────────────────────────');
}

main()
  .catch((e) => {
    console.error('❌ Error during seed:', e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
