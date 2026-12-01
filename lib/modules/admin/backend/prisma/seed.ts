import {
  CountryCode,
  ContentType,
  NotificationStatus,
  PrismaClient,
  PublishStatus,
  UserRole,
} from '@prisma/client';
import * as argon2 from 'argon2';

const prisma = new PrismaClient();

async function main() {
  const adminPassword = process.env.SEED_ADMIN_PASSWORD || 'admin123';
  const userPassword = process.env.SEED_USER_PASSWORD || 'password123';

  const adminPasswordHash = await argon2.hash(adminPassword);
  const userPasswordHash = await argon2.hash(userPassword);

  // 1. Seed Admin Accounts
  const superAdmin = await prisma.user.upsert({
    where: { email: 'admin@vbr.com' },
    update: {
      name: 'Admin',
      role: UserRole.SUPER_ADMIN,
      isActive: true,
    },
    create: {
      displayId: 'ADM-0001',
      name: 'Admin',
      email: 'admin@vbr.com',
      phone: '+60 10-000 0001',
      passwordHash: adminPasswordHash,
      role: UserRole.SUPER_ADMIN,
      isVip: true,
      isActive: true,
      lastLoginAt: new Date(),
    },
  });

  await prisma.user.upsert({
    where: { email: 'content@vbr.com' },
    update: { role: UserRole.CONTENT_ADMIN, isActive: true },
    create: {
      displayId: 'ADM-0002',
      name: 'Content Admin',
      email: 'content@vbr.com',
      phone: '+60 10-000 0002',
      passwordHash: adminPasswordHash,
      role: UserRole.CONTENT_ADMIN,
      isVip: true,
      isActive: true,
    },
  });

  await prisma.user.upsert({
    where: { email: 'notify@vbr.com' },
    update: { role: UserRole.NOTIFICATION_ADMIN, isActive: true },
    create: {
      displayId: 'ADM-0003',
      name: 'Notification Admin',
      email: 'notify@vbr.com',
      phone: '+60 10-000 0003',
      passwordHash: adminPasswordHash,
      role: UserRole.NOTIFICATION_ADMIN,
      isVip: true,
      isActive: true,
    },
  });

  // 2. Seed Mobile App Demo Users (matching AdminRepository & AuthRepository)
  const demoUsers = [
    {
      displayId: 'USR-1090',
      name: 'VBR User',
      email: 'vip@vbranalyst.com',
      phone: '+91 98765 42120',
      isVip: true,
      selectedCountry: CountryCode.malaysia,
      selectedSegment: 'mpt',
      lastLoginAt: new Date(),
    },
    {
      displayId: 'USR-1089',
      name: 'Vinoth Kannan',
      email: 'vinoth@vbr.com',
      phone: '+60 12-345 6789',
      isVip: true,
      selectedCountry: CountryCode.malaysia,
      selectedSegment: 'mpt',
      lastLoginAt: new Date(Date.now() - 15 * 60 * 1000),
    },
    {
      displayId: 'USR-1088',
      name: 'Ahmad Razak',
      email: 'ahmad.razak@gmail.com',
      phone: '+60 17-890 1234',
      isVip: false,
      selectedCountry: CountryCode.malaysia,
      selectedSegment: 'daily_draw',
      lastLoginAt: new Date(Date.now() - 45 * 60 * 1000),
    },
    {
      displayId: 'USR-1087',
      name: 'Siti Sarah',
      email: 'siti.sarah@yahoo.com',
      phone: '+60 19-456 7890',
      isVip: false,
      selectedCountry: CountryCode.malaysia,
      selectedSegment: 'east_malaysia',
      lastLoginAt: new Date(Date.now() - 2 * 60 * 60 * 1000),
    },
    {
      displayId: 'USR-1086',
      name: 'Rajesh Kumar',
      email: 'rajesh.k@outlook.com',
      phone: '+91 98765 43210',
      isVip: true,
      selectedCountry: CountryCode.india,
      selectedSegment: 'kerala_dear',
      lastLoginAt: new Date(Date.now() - 3 * 60 * 60 * 1000),
    },
    {
      displayId: 'USR-1085',
      name: 'Tan Wei Ming',
      email: 'weiming.tan@gmail.com',
      phone: '+65 9123 4567',
      isVip: true,
      selectedCountry: CountryCode.singapore,
      selectedSegment: 'singapore_pools',
      lastLoginAt: new Date(Date.now() - 26 * 60 * 60 * 1000),
    },
  ];

  for (const u of demoUsers) {
    const createdUser = await prisma.user.upsert({
      where: { email: u.email },
      update: {
        name: u.name,
        phone: u.phone,
        isVip: u.isVip,
        selectedCountry: u.selectedCountry,
        selectedSegment: u.selectedSegment,
      },
      create: {
        displayId: u.displayId,
        name: u.name,
        email: u.email,
        phone: u.phone,
        passwordHash: userPasswordHash,
        role: UserRole.USER,
        isVip: u.isVip,
        isActive: true,
        selectedCountry: u.selectedCountry,
        selectedSegment: u.selectedSegment,
        lastLoginAt: u.lastLoginAt,
      },
    });

    const existingLogs = await prisma.userLoginLog.count({
      where: { userId: createdUser.id },
    });
    if (existingLogs === 0 && u.lastLoginAt) {
      await prisma.userLoginLog.create({
        data: {
          userId: createdUser.id,
          loggedInAt: u.lastLoginAt,
          ipAddress: '127.0.0.1',
          userAgent: 'VBR-Mobile-Flutter',
        },
      });
    }
  }

  // 3. Seed Admin Role Configurations
  const roleConfigs = [
    {
      roleKey: UserRole.SUPER_ADMIN,
      roleName: 'Super Admin',
      description: 'Full access to all features',
      isActive: true,
    },
    {
      roleKey: UserRole.CONTENT_ADMIN,
      roleName: 'Content Admin',
      description: 'Manage predictions, VIP, results & app content',
      isActive: true,
    },
    {
      roleKey: UserRole.NOTIFICATION_ADMIN,
      roleName: 'Notification Admin',
      description: 'Send notifications to app users',
      isActive: true,
    },
    {
      roleKey: UserRole.VIEWER,
      roleName: 'Viewer',
      description: 'View only (no add / edit / publish)',
      isActive: false,
    },
  ];

  for (const role of roleConfigs) {
    await prisma.adminRoleConfig.upsert({
      where: { roleKey: role.roleKey },
      update: {
        roleName: role.roleName,
        description: role.description,
      },
      create: role,
    });
  }

  // 4. Seed App Settings
  await prisma.appSettings.upsert({
    where: { id: 'default' },
    update: {},
    create: {
      id: 'default',
      supportEmail: 'support@vbr.com',
      maintenanceMode: false,
      appVersion: '1.0.0',
      currentDateStr: '16 / 11 / 26',
    },
  });

  // 5. Seed App Content (welcome, about_us, terms, privacy)
  const appContents = [
    {
      contentType: ContentType.about_us,
      title: 'About Us',
      content:
        'VBR is a prediction and results information platform providing 3D and 4D prediction numbers, VIP numbers and official draw results with proof. Our goal is to deliver accurate, timely and easy-to-access information for our users.',
      logoUrl: 'assets/images/vbr_logo.png',
    },
    {
      contentType: ContentType.welcome,
      title: 'Welcome to VBR',
      content:
        'Welcome to VBR – 3D & 4D Prediction Analyst! Your trusted daily forecast companion for Malaysia, Singapore, and India lottery draws.',
      logoUrl: 'assets/images/vbr_logo.png',
    },
    {
      contentType: ContentType.terms,
      title: 'Terms and Conditions',
      content:
        '1. This app is for informational and entertainment purposes only.\n2. We do not guarantee any winning results.\n3. Users are responsible for their own decisions.\n4. The content may be updated without prior notice.',
      logoUrl: 'assets/images/vbr_logo.png',
    },
    {
      contentType: ContentType.privacy,
      title: 'Privacy Policy',
      content:
        'We value your privacy. This app does not collect any personal information without your consent.\nThe data used is only to improve app experience, such as usage analytics and notifications.',
      logoUrl: 'assets/images/vbr_logo.png',
    },
  ];

  for (const item of appContents) {
    await prisma.appContent.upsert({
      where: { contentType: item.contentType },
      update: {
        title: item.title,
        content: item.content,
        logoUrl: item.logoUrl,
      },
      create: item,
    });
  }

  // 6. Seed Predictions (5 segments matching mobile & admin UI)
  const predictions = [
    {
      segment: 'mpt',
      country: CountryCode.malaysia,
      countryName: 'Malaysia',
      date: '16 / 11 / 26',
      baseNumbers: ['0875', '9081', '7806', '1780', '7820', '3807', '8704'],
      numbers3D: ['087', '908', '780', '178', '782', '380', '870'],
      extra3D: '087',
      todayFocus: '9087',
      focusLabel: 'MPT',
      abcNumbers: [],
      numbers4D: [],
      status: PublishStatus.Published,
    },
    {
      segment: 'daily_draw',
      country: CountryCode.malaysia,
      countryName: 'Malaysia',
      date: '16 / 11 / 26',
      baseNumbers: ['1234', '5678', '9012', '3456', '7890', '2345', '6789'],
      numbers3D: ['123', '567', '901', '345', '789', '234', '678'],
      extra3D: '567',
      todayFocus: '5678',
      focusLabel: 'GD / 9L',
      abcNumbers: [],
      numbers4D: [],
      status: PublishStatus.Published,
    },
    {
      segment: 'east_malaysia',
      country: CountryCode.malaysia,
      countryName: 'Malaysia',
      date: '16 / 11 / 26',
      baseNumbers: ['4321', '8765', '2109', '6543', '0987', '5432', '9876'],
      numbers3D: ['432', '876', '210', '654', '098', '543', '987'],
      extra3D: '432',
      todayFocus: '4321',
      focusLabel: 'Sabah / Sarawak / Sandakan',
      abcNumbers: [],
      numbers4D: [],
      status: PublishStatus.Published,
    },
    {
      segment: 'singapore_pools',
      country: CountryCode.singapore,
      countryName: 'Singapore Pools',
      date: '16 / 11 / 26',
      baseNumbers: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
      numbers3D: ['087', '908', '780'],
      extra3D: '087',
      todayFocus: '7806',
      focusLabel: 'Singapore Pools',
      abcNumbers: [],
      numbers4D: [],
      status: PublishStatus.Published,
    },
    {
      segment: 'kerala_dear',
      country: CountryCode.india,
      countryName: 'India',
      date: '16 / 11 / 26',
      baseNumbers: ['5192', '9087', '3614', '8835'],
      numbers3D: ['192', '087', '614', '835'],
      extra3D: '192',
      todayFocus: '9087',
      focusLabel: 'Kerala Dear',
      abcNumbers: ['192', '087', '614', '835'],
      numbers4D: ['5192', '9087', '3614', '8835'],
      status: PublishStatus.Published,
    },
  ];

  for (const pred of predictions) {
    await prisma.prediction.upsert({
      where: { segment: pred.segment },
      update: pred,
      create: pred,
    });
  }

  // 7. Seed VIP Numbers (including Malaysia 3 segments, Singapore, India 4-category VIP)
  const vipSeeds = [
    {
      country: 'Malaysia',
      countryType: CountryCode.malaysia,
      provider: 'Magnum / Sports Toto / MPT',
      segment: 'mpt',
      date: '24 Nov 2026',
      numbers: ['0875', '9087', '7806'],
      numbers3D: ['087', '908', '780'],
      status: PublishStatus.Published,
      type: 'Focus',
      todayFocus: '9087',
    },
    {
      country: 'Malaysia',
      countryType: CountryCode.malaysia,
      provider: 'Daily Draw Grand Dragon / 9 Lotto',
      segment: 'daily_draw',
      date: '24 Nov 2026',
      numbers: ['1234', '5678', '9012'],
      numbers3D: ['123', '567', '901'],
      status: PublishStatus.Published,
      type: 'Focus',
      todayFocus: '5678',
    },
    {
      country: 'Malaysia',
      countryType: CountryCode.malaysia,
      provider: 'Sabah 88, Sarawak, Sandakan',
      segment: 'east_malaysia',
      date: '24 Nov 2026',
      numbers: ['4321', '8765', '2109'],
      numbers3D: ['432', '876', '210'],
      status: PublishStatus.Published,
      type: 'Focus',
      todayFocus: '4321',
    },
    {
      country: 'Singapore',
      countryType: CountryCode.singapore,
      provider: 'Singapore 4D',
      segment: 'singapore_pools',
      date: '24 Nov 2026',
      numbers: ['5192', '3614', '8835'],
      numbers3D: ['192', '614', '835'],
      status: PublishStatus.Published,
      type: 'Focus',
      todayFocus: '7806',
    },
    {
      country: 'India',
      countryType: CountryCode.india,
      provider: 'Dear and Kerala',
      segment: 'kerala_dear',
      date: '24 Nov 2026',
      numbers: ['140', '3140'],
      numbers3D: ['140', '192', '087'],
      status: PublishStatus.Published,
      type: 'VIP',
      todayFocus: '3140',
      allBoard: '0',
      abc: '140',
      abAcBc: '10, 14, 40',
      d4: '3140',
    },
  ];

  for (const vip of vipSeeds) {
    await prisma.vipNumber.upsert({
      where: {
        segment_type: {
          segment: vip.segment,
          type: vip.type,
        },
      },
      update: vip,
      create: vip,
    });
  }

  // 8. Seed Weekly & Monthly Follow Images and Numbers
  const followImages = [
    {
      keyName: 'Malaysia_mpt',
      countryType: CountryCode.malaysia,
      segment: 'mpt',
      title: 'Magnum, Da Ma Cai, Sports Toto, MPT',
      imageUrl: 'assets/images/monthly_follow_daily_draw.jpg',
      documentName: 'MPT_Follow_Number.jpg',
      month: 'November 2026',
    },
    {
      keyName: 'Malaysia_daily_draw',
      countryType: CountryCode.malaysia,
      segment: 'daily_draw',
      title: 'Daily Draw Grand Dragon / 9 Lotto',
      imageUrl: 'assets/images/monthly_follow_daily_draw.jpg',
      documentName: 'Grand_Dragon_Follow_Number.jpg',
      month: 'November 2026',
    },
    {
      keyName: 'Malaysia_east_malaysia',
      countryType: CountryCode.malaysia,
      segment: 'east_malaysia',
      title: 'Sabah 88, Sarawak, Sandakan',
      imageUrl: 'assets/images/monthly_follow_daily_draw.jpg',
      documentName: 'East_Malaysia_Follow_Number.jpg',
      month: 'November 2026',
    },
    {
      keyName: 'Singapore',
      countryType: CountryCode.singapore,
      segment: 'singapore_pools',
      title: 'Singapore Pools',
      imageUrl: 'assets/images/monthly_follow_daily_draw.jpg',
      documentName: 'Singapore_Pools_Follow_Number.jpg',
      month: 'November 2026',
    },
  ];

  for (const img of followImages) {
    await prisma.monthlyFollowImage.upsert({
      where: { keyName: img.keyName },
      update: img,
      create: img,
    });
  }

  const existingFollowNums = await prisma.monthlyFollowNumber.count();
  if (existingFollowNums === 0) {
    const followNums = [
      { dateLabel: '01 Nov', number: '9087' },
      { dateLabel: '02 Nov', number: '7806' },
      { dateLabel: '03 Nov', number: '8704' },
      { dateLabel: '04 Nov', number: '1780' },
      { dateLabel: '05 Nov', number: '7820' },
      { dateLabel: '06 Nov', number: '3807' },
      { dateLabel: '07 Nov', number: '0875' },
      { dateLabel: '08 Nov', number: '4912' },
      { dateLabel: '09 Nov', number: '6283' },
      { dateLabel: '10 Nov', number: '5190' },
      { dateLabel: '11 Nov', number: '3741' },
      { dateLabel: '12 Nov', number: '8264' },
    ];
    await prisma.monthlyFollowNumber.createMany({
      data: followNums.map((item, idx) => ({
        country: CountryCode.malaysia,
        segment: 'mpt',
        month: 'November 2026',
        dateLabel: item.dateLabel,
        number: item.number,
        sortOrder: idx + 1,
      })),
    });
  }

  // 9. Seed Draw Results & Winning Proofs
  const existingResults = await prisma.drawResult.count();
  if (existingResults === 0) {
    await prisma.drawResult.createMany({
      data: [
        {
          country: 'Malaysia',
          countryType: CountryCode.malaysia,
          provider: 'Magnum / Sports Toto / MPT',
          segment: 'mpt',
          type: '4D',
          drawDate: '24 Nov 2026',
          firstPrize: '9087',
          secondPrize: '7806',
          thirdPrize: '0875',
          title: 'Malaysia 4D',
          prize: '1st: 9087',
          filterCategory: 'Malaysia',
          proofUrl: 'assets/images/proof_magnum_24nov.png',
          documentName: 'Magnum 4D Official Results - 24 Nov 2026.pdf',
          caption: 'Magnum 4D Official Results - 24 Nov 2026',
          isLatest: true,
          status: PublishStatus.Published,
        },
        {
          country: 'Malaysia',
          countryType: CountryCode.malaysia,
          provider: 'Magnum / Sports Toto / MPT',
          segment: 'mpt',
          type: '3D',
          drawDate: '24 Nov 2026',
          firstPrize: '087',
          secondPrize: '908',
          thirdPrize: '780',
          title: 'Malaysia 3D',
          prize: '1st: 087',
          filterCategory: 'Malaysia',
          proofUrl: 'assets/images/proof_magnum_24nov.png',
          documentName: 'Magnum 3D Official Results - 24 Nov 2026.pdf',
          caption: 'Magnum 3D Official Results - 24 Nov 2026',
          isLatest: false,
          status: PublishStatus.Published,
        },
        {
          country: 'Singapore',
          countryType: CountryCode.singapore,
          provider: 'Singapore 4D',
          segment: 'singapore_pools',
          type: '4D',
          drawDate: '23 Nov 2026',
          firstPrize: '5192',
          secondPrize: '3614',
          thirdPrize: '8835',
          title: 'Singapore 4D',
          prize: '1st: 5192',
          filterCategory: 'Singapore',
          proofUrl: 'assets/images/proof_sg_23nov.png',
          documentName: 'Singapore 4D Official Results - 23 Nov 2026.pdf',
          caption: 'Singapore 4D Official Results - 23 Nov 2026',
          isLatest: true,
          status: PublishStatus.Published,
        },
        {
          country: 'India',
          countryType: CountryCode.india,
          provider: 'India (Kerala)',
          segment: 'kerala_dear',
          type: '4D',
          drawDate: '23 Nov 2026',
          firstPrize: '7625',
          secondPrize: '9876',
          thirdPrize: '4567',
          title: 'Kerala Lottery',
          prize: '1st: 7625',
          filterCategory: 'India',
          proofUrl: 'assets/images/proof_kerala_23nov.png',
          documentName: 'Kerala Lottery Official Results - 23 Nov 2026.pdf',
          caption: 'Kerala Lottery Official Results - 23 Nov 2026',
          isLatest: true,
          status: PublishStatus.Published,
        },
      ],
    });
  }

  const existingProofs = await prisma.winningProof.count();
  if (existingProofs === 0) {
    await prisma.winningProof.createMany({
      data: [
        {
          country: CountryCode.malaysia,
          segment: 'mpt',
          date: '15 Nov 2025',
          market: 'Malaysia 4D (Magnum)',
          predicted: '1234',
          result: '1st Prize: 1234',
          status: '100% DIRECT HIT',
          badgeColor: '#00E676',
          proofUrl: 'assets/images/proof_magnum_24nov.png',
        },
        {
          country: CountryCode.singapore,
          segment: 'singapore_pools',
          date: '14 Nov 2025',
          market: 'Singapore Pools (4D)',
          predicted: '5678',
          result: '1st Prize: 5678',
          status: 'EXACT MATCH',
          badgeColor: '#00E5FF',
          proofUrl: 'assets/images/proof_sg_23nov.png',
        },
        {
          country: CountryCode.india,
          segment: 'kerala_dear',
          date: '13 Nov 2025',
          market: 'Kerala Dear Lottery',
          predicted: '9876',
          result: 'Super Prize: 9876',
          status: 'JACKPOT HIT',
          badgeColor: '#FFD54F',
          proofUrl: 'assets/images/proof_kerala_23nov.png',
        },
        {
          country: CountryCode.malaysia,
          segment: 'mpt',
          date: '12 Nov 2025',
          market: 'Sports Toto 4D',
          predicted: '9087',
          result: 'Top Focus: 9087',
          status: 'VIP HIT',
          badgeColor: '#FFC107',
          proofUrl: 'assets/images/proof_magnum_24nov.png',
        },
      ],
    });
  }

  // 10. Seed Notifications
  const existingNotifications = await prisma.notification.count();
  if (existingNotifications === 0) {
    await prisma.notification.createMany({
      data: [
        {
          title: "Today's 4D Prediction",
          message: "Today's focus number is 9087. Check the prediction list now!",
          audience: 'All Countries',
          scheduledAt: '—',
          sentAt: '24 Nov 2026, 10:30 AM',
          status: NotificationStatus.Sent,
          iconType: 'prediction',
          iconColor: '#FFD54F',
          createdById: superAdmin.id,
        },
        {
          title: 'New VIP Numbers Available',
          message: 'Exclusive VIP numbers updated for Malaysia Magnum & Sports Toto.',
          audience: 'Malaysia',
          scheduledAt: '—',
          sentAt: '23 Nov 2026, 09:00 AM',
          status: NotificationStatus.Sent,
          iconType: 'vip',
          iconColor: '#FFC107',
          createdById: superAdmin.id,
        },
        {
          title: 'Draw Result Update',
          message: 'Official Singapore 4D winning results published with certified proof.',
          audience: 'Singapore',
          scheduledAt: '—',
          sentAt: '23 Nov 2026, 08:45 AM',
          status: NotificationStatus.Sent,
          iconType: 'result',
          iconColor: '#FF9800',
          createdById: superAdmin.id,
        },
      ],
    });
  }

  // 11. Seed Recent Admin Activity Logs
  const existingActivities = await prisma.adminActivityLog.count();
  if (existingActivities === 0) {
    await prisma.adminActivityLog.createMany({
      data: [
        {
          activity: 'Published prediction numbers',
          country: 'Malaysia',
          byName: 'Admin',
          byUserId: superAdmin.id,
        },
        {
          activity: 'Updated VIP numbers',
          country: 'Singapore',
          byName: 'Admin',
          byUserId: superAdmin.id,
        },
        {
          activity: 'Published draw results & proof',
          country: 'Malaysia',
          byName: 'Admin',
          byUserId: superAdmin.id,
        },
        {
          activity: 'Updated app content (About Us)',
          country: 'All Countries',
          byName: 'Admin',
          byUserId: superAdmin.id,
        },
      ],
    });
  }

  console.log('VBR seed completed successfully.');
}

main()
  .catch((error) => {
    console.error('Seed failed:', error);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
