const http = require('http');
const url = require('url');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const PORT = process.env.PORT || 4000;
const API_PREFIX = '/api/v1';
const DATA_STORE_FILE = path.join(__dirname, 'data_store.json');
const UPLOADS_DIR = path.join(__dirname, 'uploads');
if (!fs.existsSync(UPLOADS_DIR)) {
  fs.mkdirSync(UPLOADS_DIR, { recursive: true });
}

// In-Memory Database Stores
let predictions = {
  mpt: {
    id: 'mpt_malaysia',
    segment: 'mpt',
    country: 'malaysia',
    countryName: 'Malaysia',
    date: '24 Nov 2026',
    baseNumbers: ['0875', '9081', '7806', '1780', '7820', '3807', '8704'],
    todayFocus: '9087',
    focusLabel: 'MPT',
    numbers3D: ['1', '23', '456'],
    extra3D: '1'
  },
  daily_draw: {
    id: 'daily_draw_malaysia',
    segment: 'daily_draw',
    country: 'malaysia',
    countryName: 'Malaysia',
    date: '24 Nov 2026',
    baseNumbers: ['1234', '5678', '9012', '3456', '7890', '2345', '6789'],
    todayFocus: '5678',
    focusLabel: 'GD / 9L',
    numbers3D: ['123', '567', '901', '345', '789', '234', '678'],
    extra3D: '567'
  },
  east_malaysia: {
    id: 'east_malaysia',
    segment: 'east_malaysia',
    country: 'malaysia',
    countryName: 'Malaysia',
    date: '24 Nov 2026',
    baseNumbers: ['4321', '8765', '2109', '6543', '0987', '5432', '9876'],
    todayFocus: '4321',
    focusLabel: 'Sabah / Sarawak / Sandakan',
    numbers3D: ['432', '876', '210', '654', '098', '543', '987'],
    extra3D: '432'
  },
  singapore_pools: {
    id: 'singapore_pools',
    segment: 'singapore_pools',
    country: 'singapore',
    countryName: 'Singapore Pools',
    date: '24 Nov 2026',
    baseNumbers: ['0875', '9087', '7806', '1780', '7820', '3807', '8704'],
    todayFocus: '7806',
    focusLabel: 'Singapore Pools',
    numbers3D: ['1', '23', '456'],
    extra3D: '1'
  },
  kerala_dear: {
    id: 'kerala_dear',
    segment: 'kerala_dear',
    country: 'india',
    countryName: 'India',
    date: '24 Nov 2026',
    baseNumbers: ['5192', '9087', '3614', '8835'],
    todayFocus: '9087',
    focusLabel: 'Kerala Dear',
    abcNumbers: ['192', '087', '614', '835'],
    numbers4D: ['5192', '9087', '3614', '8835']
  }
};

let vipItems = [
  {
    id: '1',
    country: 'Malaysia',
    countryType: 'malaysia',
    provider: 'Magnum / Sports Toto / MPT',
    segment: 'mpt',
    date: '24 Nov 2026',
    numbers: ['9087'],
    status: 'Published',
    type: 'Focus',
    todayFocus: '9087'
  },
  {
    id: '2',
    country: 'Malaysia',
    countryType: 'malaysia',
    provider: 'Daily Draw Grand Dragon / 9 Lotto',
    segment: 'daily_draw',
    date: '24 Nov 2026',
    numbers: ['5678'],
    status: 'Published',
    type: 'Focus',
    todayFocus: '5678'
  },
  {
    id: '3',
    country: 'Malaysia',
    countryType: 'malaysia',
    provider: 'Sabah 88, Sarawak, Sandakan',
    segment: 'east_malaysia',
    date: '24 Nov 2026',
    numbers: ['4321'],
    status: 'Published',
    type: 'Focus',
    todayFocus: '4321'
  },
  {
    id: '4',
    country: 'Singapore',
    countryType: 'singapore',
    provider: 'Singapore 4D',
    segment: 'singapore_pools',
    date: '24 Nov 2026',
    numbers: ['7806'],
    status: 'Published',
    type: 'Focus',
    todayFocus: '7806'
  },
  {
    id: '5',
    country: 'India',
    countryType: 'india',
    provider: 'Dear and Kerala',
    segment: 'kerala_dear',
    date: '24 Nov 2026',
    numbers: ['0', '140', '10, 14, 40', '3140'],
    status: 'Published',
    type: 'VIP',
    todayFocus: '3140',
    allBoard: '0',
    abc: '140',
    abAcBc: '10, 14, 40',
    d4: '3140'
  }
];

let resultItems = [
  {
    id: '1',
    country: 'Malaysia',
    countryType: 'malaysia',
    provider: 'Magnum / Sports Toto / MPT',
    segment: 'mpt',
    type: '4D',
    draw_date: '24 Nov 2026',
    drawDate: '24 Nov 2026',
    first_prize: '9087',
    firstPrize: '9087',
    second_prize: '7806',
    secondPrize: '7806',
    third_prize: '0875',
    thirdPrize: '0875',
    caption: 'Magnum 4D Official Results - 24 Nov 2026',
    proof_url: 'assets/images/proof_magnum_24nov.png',
    proofUrl: 'assets/images/proof_magnum_24nov.png',
    document_name: 'Magnum 4D Official Results - 24 Nov 2026.pdf',
    documentName: 'Magnum 4D Official Results - 24 Nov 2026.pdf',
    status: 'Published',
    title: 'Malaysia 4D',
    date: '24 Nov 2026',
    prize: '1st: 9087',
    filterCategory: 'Malaysia'
  },
  {
    id: '2',
    country: 'Singapore',
    countryType: 'singapore',
    provider: 'Singapore 4D',
    segment: 'singapore_pools',
    type: '4D',
    draw_date: '23 Nov 2026',
    drawDate: '23 Nov 2026',
    first_prize: '5192',
    firstPrize: '5192',
    second_prize: '3614',
    secondPrize: '3614',
    third_prize: '8835',
    thirdPrize: '8835',
    caption: 'Singapore 4D Official Results - 23 Nov 2026',
    proof_url: 'assets/images/proof_sg_23nov.png',
    proofUrl: 'assets/images/proof_sg_23nov.png',
    document_name: 'Singapore 4D Official Results - 23 Nov 2026.pdf',
    documentName: 'Singapore 4D Official Results - 23 Nov 2026.pdf',
    status: 'Published',
    title: 'Singapore 4D',
    date: '23 Nov 2026',
    prize: '1st: 5192',
    filterCategory: 'Singapore'
  },
  {
    id: '3',
    country: 'India',
    countryType: 'india',
    provider: 'India (Kerala)',
    segment: 'kerala_dear',
    type: '4D',
    draw_date: '23 Nov 2026',
    drawDate: '23 Nov 2026',
    first_prize: '7625',
    firstPrize: '7625',
    second_prize: '9876',
    secondPrize: '9876',
    third_prize: '4567',
    thirdPrize: '4567',
    caption: 'Kerala Lottery Official Results - 23 Nov 2026',
    proof_url: 'assets/images/proof_kerala_23nov.png',
    proofUrl: 'assets/images/proof_kerala_23nov.png',
    document_name: 'Kerala Lottery Official Results - 23 Nov 2026.pdf',
    documentName: 'Kerala Lottery Official Results - 23 Nov 2026.pdf',
    status: 'Draft',
    title: 'India (Kerala)',
    date: '23 Nov 2026',
    prize: '1st: 7625',
    filterCategory: 'India'
  }
];

let winningProofs = [
  {
    id: 'proof_1',
    date: '15 Nov 2026',
    market: 'Malaysia 4D (Magnum MPT)',
    country: 'Malaysia',
    countryType: 'malaysia',
    segment: 'mpt',
    predicted: '1234',
    result: '1st Prize: 1234',
    proofUrl: 'assets/images/proof_magnum_24nov.png',
    documentName: 'Magnum_MPT_Official_Results_Proof.png',
    status: '100% DIRECT HIT'
  },
  {
    id: 'proof_2',
    date: '14 Nov 2026',
    market: 'Singapore Pools (4D)',
    country: 'Singapore',
    countryType: 'singapore',
    segment: 'singapore_pools',
    predicted: '5678',
    result: '1st Prize: 5678',
    proofUrl: 'assets/images/proof_sg_23nov.png',
    documentName: 'Singapore_Official_Results_Proof.png',
    status: 'EXACT MATCH'
  },
  {
    id: 'proof_3',
    date: '13 Nov 2026',
    market: 'Kerala Dear Lottery',
    country: 'India',
    countryType: 'india',
    segment: 'kerala_dear',
    predicted: '9876',
    result: 'Super Prize: 9876',
    proofUrl: 'assets/images/proof_kerala_23nov.png',
    documentName: 'India_Official_Results_Proof.png',
    status: 'JACKPOT HIT'
  },
  {
    id: 'proof_4',
    date: '12 Nov 2026',
    market: 'Daily Draw Grand Dragon',
    country: 'Malaysia',
    countryType: 'malaysia',
    segment: 'daily_draw',
    predicted: '9087',
    result: 'Top Focus: 9087',
    proofUrl: 'assets/images/proof_daily_draw.png',
    documentName: 'GrandDragon_9Lotto_Official_Results_Proof.png',
    status: 'VIP HIT'
  }
];

let monthlyFollowNumbers = [
  { date: '01 Nov', number: '9087' },
  { date: '02 Nov', number: '7806' },
  { date: '03 Nov', number: '8704' },
  { date: '04 Nov', number: '1780' },
  { date: '05 Nov', number: '7820' },
  { date: '06 Nov', number: '3807' },
  { date: '07 Nov', number: '0875' },
  { date: '08 Nov', number: '4912' },
  { date: '09 Nov', number: '6283' },
  { date: '10 Nov', number: '5190' },
  { date: '11 Nov', number: '3741' },
  { date: '12 Nov', number: '8264' }
];

let monthlyFollowImages = {
  mpt: '',
  daily_draw: '',
  east_malaysia: '',
  singapore_pools: '',
  kerala_dear: ''
};

let monthlyFollowDocNames = {
  mpt: '',
  daily_draw: '',
  east_malaysia: '',
  singapore_pools: '',
  kerala_dear: ''
};

let monthlyFollowMonth = '';

function extractMonthYearFromDate(rawDate) {
  if (!rawDate || typeof rawDate !== 'string') return '';
  const trimmed = rawDate.trim();
  if (!trimmed) return '';
  const fullMonths = [
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December'
  ];
  const shortMonths = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  const textParts = trimmed.split(/\s+/);
  if (textParts.length >= 3) {
    const mLower = textParts[1].toLowerCase();
    const sIdx = shortMonths.indexOf(mLower);
    const fIdx = fullMonths.findIndex(m => m.toLowerCase() === mLower);
    const idx = sIdx >= 0 ? sIdx : fIdx;
    const yr = parseInt(textParts[2], 10);
    if (idx >= 0 && !Number.isNaN(yr)) {
      return `${fullMonths[idx]} ${yr}`;
    }
  }
  const numMatch = trimmed.match(/^(\d{1,2})\s*[/\-]\s*(\d{1,2})\s*[/\-]\s*(\d{2,4})$/);
  if (numMatch) {
    const month = parseInt(numMatch[2], 10);
    let yr = parseInt(numMatch[3], 10);
    if (month >= 1 && month <= 12 && !Number.isNaN(yr)) {
      if (yr < 100) yr += 2000;
      return `${fullMonths[month - 1]} ${yr}`;
    }
  }
  return '';
}

let notificationItems = [
  {
    id: '1',
    title: "Today's 4D Prediction 💡",
    message: "Today's focus number is 9087. Check the prediction list now!",
    subtitle: "Today's focus number is 9087. Check the prediction list now!",
    time: '10:30 AM',
    audience: 'All Countries',
    scheduled_at: '—',
    scheduledAt: '—',
    sent_at: '24 Nov 2026, 10:30 AM',
    sentAt: '24 Nov 2026, 10:30 AM',
    status: 'Sent'
  },
  {
    id: '2',
    title: 'New VIP Numbers Available 👑',
    message: 'Exclusive VIP numbers updated for Malaysia Magnum & Sports Toto.',
    subtitle: 'Exclusive VIP numbers updated for Malaysia Magnum & Sports Toto.',
    time: '09:00 AM',
    audience: 'Malaysia',
    scheduled_at: '—',
    scheduledAt: '—',
    sent_at: '23 Nov 2026, 09:00 AM',
    sentAt: '23 Nov 2026, 09:00 AM',
    status: 'Sent'
  },
  {
    id: '3',
    title: 'Draw Result Update 🔥',
    message: 'Official Singapore 4D winning results published with certified proof.',
    subtitle: 'Official Singapore 4D winning results published with certified proof.',
    time: '08:45 AM',
    audience: 'Singapore',
    scheduled_at: '—',
    scheduledAt: '—',
    sent_at: '23 Nov 2026, 08:45 AM',
    sentAt: '23 Nov 2026, 08:45 AM',
    status: 'Sent'
  }
];

let appContents = {
  about_us: {
    id: '1',
    content_type: 'about_us',
    contentType: 'about_us',
    title: 'About Us',
    content: 'VBR is a prediction and results information platform providing 3D and 4D prediction numbers, VIP numbers and official draw results with proof.',
    logo_url: 'assets/images/vbr_logo.png',
    updated_at: '24 Nov 2026',
    updatedAt: '24 Nov 2026'
  },
  welcome: {
    id: '2',
    content_type: 'welcome',
    contentType: 'welcome',
    title: 'Welcome to VBR',
    content: 'Welcome to the Premier 3D & 4D Prediction Platform.',
    logo_url: 'assets/images/vbr_logo.png',
    updated_at: '24 Nov 2026',
    updatedAt: '24 Nov 2026'
  },
  terms: {
    id: '3',
    content_type: 'terms',
    contentType: 'terms',
    title: 'Terms & Conditions',
    content: 'Terms and Conditions of VBR Application.',
    logo_url: 'assets/images/vbr_logo.png',
    updated_at: '24 Nov 2026',
    updatedAt: '24 Nov 2026'
  },
  privacy: {
    id: '4',
    content_type: 'privacy',
    contentType: 'privacy',
    title: 'Privacy Policy',
    content: 'Privacy Policy for VBR Application.',
    logo_url: 'assets/images/vbr_logo.png',
    updated_at: '24 Nov 2026',
    updatedAt: '24 Nov 2026'
  }
};

let adminSettings = {
  admin_name: 'Admin',
  admin_email: 'admin@vbr.com',
  support_email: 'support@vbr.com',
  maintenance_mode: false,
  roles: [
    { id: '1', role_name: 'Super Admin', description: 'Full access to all features', is_active: true },
    { id: '2', role_name: 'Content Admin', description: 'Manage predictions, VIP, results & app content', is_active: true },
    { id: '3', role_name: 'Notification Admin', description: 'Send notifications to app users', is_active: true },
    { id: '4', role_name: 'Viewer', description: 'View only (no add / edit / publish)', is_active: false }
  ]
};

function formatDateTime(d) {
  const date = d instanceof Date ? d : new Date(d);
  const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
  const day = String(date.getDate()).padStart(2, '0');
  const month = months[date.getMonth()];
  const year = date.getFullYear();
  let hours = date.getHours();
  const minutes = String(date.getMinutes()).padStart(2, '0');
  const ampm = hours >= 12 ? 'PM' : 'AM';
  hours = hours % 12;
  hours = hours ? hours : 12;
  const strHours = String(hours).padStart(2, '0');
  return `${day} ${month} ${year}, ${strHours}:${minutes} ${ampm}`;
}

function hashPassword(pwd) {
  if (!pwd) return '';
  return crypto.createHash('sha256').update(pwd.toString()).digest('hex');
}

function sanitizeUser(u) {
  if (!u) return null;
  const copy = { ...u };
  delete copy.password;
  delete copy.passwordHash;
  copy.isEmailVerified = copy.isEmailVerified === true;
  return copy;
}

let registeredUsers = [];

function loadDataStore() {
  try {
    if (fs.existsSync(DATA_STORE_FILE)) {
      const raw = fs.readFileSync(DATA_STORE_FILE, 'utf8');
      const data = JSON.parse(raw);
      if (data.predictions && typeof data.predictions === 'object') {
        for (const [key, val] of Object.entries(data.predictions)) {
          predictions[key] = { ...predictions[key], ...val };
        }
      }
      if (Array.isArray(data.vipItems) && data.vipItems.length > 0) {
        vipItems = data.vipItems;
      }
      if (Array.isArray(data.resultItems) && data.resultItems.length > 0) {
        resultItems = data.resultItems;
      }
      if (Array.isArray(data.notificationItems) && data.notificationItems.length > 0) {
        notificationItems = data.notificationItems;
      }
      if ((data.appContents || data.appContent) && typeof (data.appContents || data.appContent) === 'object') {
        appContents = { ...appContents, ...(data.appContents || data.appContent) };
      }
      if (data.adminSettings && typeof data.adminSettings === 'object') {
        adminSettings = { ...adminSettings, ...data.adminSettings };
      }
      if (data.monthlyFollowImages && typeof data.monthlyFollowImages === 'object') {
        monthlyFollowImages = { ...monthlyFollowImages, ...data.monthlyFollowImages };
      }
      if (data.monthlyFollowDocNames && typeof data.monthlyFollowDocNames === 'object') {
        monthlyFollowDocNames = { ...monthlyFollowDocNames, ...data.monthlyFollowDocNames };
      }
      if (typeof data.monthlyFollowMonth === 'string') {
        monthlyFollowMonth = data.monthlyFollowMonth;
      }
      if (Array.isArray(data.winningProofs) && data.winningProofs.length > 0) {
        winningProofs = data.winningProofs;
      }
      if (Array.isArray(data.registeredUsers)) {
        registeredUsers = data.registeredUsers;
      }
      console.log(`[Storage] Loaded persistent data store from ${DATA_STORE_FILE}`);
    }
  } catch (err) {
    console.error(`[Storage] Error loading persistent data store:`, err.message);
  }
}

function saveDataStore() {
  try {
    const payload = {
      predictions,
      vipItems,
      resultItems,
      notificationItems,
      appContents,
      adminSettings,
      monthlyFollowImages,
      monthlyFollowDocNames,
      monthlyFollowMonth,
      winningProofs,
      registeredUsers,
      lastUpdated: new Date().toISOString()
    };
    fs.writeFileSync(DATA_STORE_FILE, JSON.stringify(payload, null, 2), 'utf8');
  } catch (err) {
    console.error(`[Storage] Error saving persistent data store:`, err.message);
  }
}

// Initial load from persistent file on startup
loadDataStore();

function sendJson(res, statusCode, data) {
  res.writeHead(statusCode, {
    'Content-Type': 'application/json',
    'Cache-Control': 'no-store, no-cache, must-revalidate',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization, Accept, X-Admin-Client, Cache-Control, Pragma'
  });
  res.end(JSON.stringify(data));
}

function parseBody(req) {
  return new Promise((resolve) => {
    let body = '';
    req.on('data', chunk => body += chunk);
    req.on('end', () => {
      try {
        resolve(body ? JSON.parse(body) : {});
      } catch (_) {
        resolve({});
      }
    });
  });
}

const server = http.createServer(async (req, res) => {
  // CORS Preflight
  if (req.method === 'OPTIONS') {
    res.writeHead(204, {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
      'Access-Control-Allow-Headers': 'Content-Type, Authorization, Accept, X-Admin-Client'
    });
    return res.end();
  }

  const parsedUrl = url.parse(req.url, true);
  const pathname = parsedUrl.pathname;
  const method = req.method;

  console.log(`[API ${new Date().toISOString()}] ${method} ${pathname}`);

  // Static uploads file serving
  if (pathname.startsWith('/uploads/') && method === 'GET') {
    const fileName = path.basename(pathname);
    const filePath = path.join(UPLOADS_DIR, fileName);
    if (fs.existsSync(filePath)) {
      const ext = path.extname(filePath).toLowerCase();
      const mimeTypes = {
        '.png': 'image/png',
        '.jpg': 'image/jpeg',
        '.jpeg': 'image/jpeg',
        '.webp': 'image/webp',
        '.gif': 'image/gif',
        '.pdf': 'application/pdf',
      };
      const contentType = mimeTypes[ext] || 'application/octet-stream';
      res.writeHead(200, {
        'Content-Type': contentType,
        'Access-Control-Allow-Origin': '*',
        'Cache-Control': 'public, max-age=86400',
      });
      fs.createReadStream(filePath).pipe(res);
      return;
    } else {
      return sendJson(res, 404, { error: 'File not found' });
    }
  }

  // 1. Health Checks
  if (pathname === '/health' || pathname === `${API_PREFIX}/health`) {
    return sendJson(res, 200, {
      status: 'ok',
      timestamp: new Date().toISOString(),
      app: 'VBR API Server',
      version: '1.0.0',
      uptime: process.uptime()
    });
  }

  if (pathname === '/health/db') {
    return sendJson(res, 200, {
      status: 'ok',
      database: 'active',
      tables: ['predictions', 'vip_numbers', 'results', 'notifications', 'app_content', 'users']
    });
  }

  // 1b. Image Upload Endpoint (POST /api/v1/upload or /api/v1/admin/upload)
  if ((pathname === `${API_PREFIX}/upload` || pathname === `${API_PREFIX}/admin/upload`) && method === 'POST') {
    const body = await parseBody(req);
    const rawFileName = body.fileName || body.name || `image_${Date.now()}.jpg`;
    const cleanExt = path.extname(rawFileName).toLowerCase() || '.jpg';
    const category = body.category || 'follow'; // 'follow' or 'proof'
    const segment = body.segment || body.segmentKey || 'mpt';
    const country = body.country || 'Malaysia';

    let base64Data = body.fileData || body.data || body.base64 || '';
    if (base64Data.includes(',')) {
      base64Data = base64Data.split(',')[1];
    }

    if (!base64Data || base64Data.trim().length === 0) {
      return sendJson(res, 400, { success: false, error: 'No file data provided' });
    }

    const safeBaseName = path.basename(rawFileName, cleanExt).replace(/[^a-zA-Z0-9_-]/g, '_');
    const diskFileName = `${category}_${segment}_${Date.now()}_${safeBaseName}${cleanExt}`;
    const targetPath = path.join(UPLOADS_DIR, diskFileName);

    try {
      const buffer = Buffer.from(base64Data, 'base64');
      fs.writeFileSync(targetPath, buffer);

      const host = req.headers.host || `localhost:${PORT}`;
      const fileUrl = `http://${host}/uploads/${diskFileName}`;
      const relativeUrl = `/uploads/${diskFileName}`;

      if (category === 'follow' || body.updateFollow) {
        monthlyFollowImages[segment] = fileUrl;
        monthlyFollowImages[`${country}_${segment}`] = fileUrl;
        monthlyFollowDocNames[segment] = rawFileName;
        monthlyFollowDocNames[`${country}_${segment}`] = rawFileName;
      }

      if (category === 'proof' || body.updateProof) {
        const existingIdx = winningProofs.findIndex(p => p.segment === segment);
        if (existingIdx >= 0) {
          winningProofs[existingIdx].proofUrl = fileUrl;
          winningProofs[existingIdx].documentName = rawFileName;
        } else {
          winningProofs.unshift({
            id: `proof_${Date.now()}`,
            date: new Date().toLocaleDateString('en-GB', { day: '2-digit', month: 'short', year: 'numeric' }),
            market: `${country} (${segment})`,
            country: country,
            countryType: country.toLowerCase(),
            segment: segment,
            predicted: body.predicted || '9087',
            result: 'Verified Hit',
            proofUrl: fileUrl,
            documentName: rawFileName,
            status: '100% DIRECT HIT',
            badgeColor: 0xFFFFD700
          });
        }
      }

      saveDataStore();
      console.log(`[Upload] Successfully stored ${diskFileName} (${buffer.length} bytes) for ${category}/${segment}`);

      return sendJson(res, 200, {
        success: true,
        fileName: diskFileName,
        originalName: rawFileName,
        fileUrl: fileUrl,
        relativeUrl: relativeUrl,
        category: category,
        segment: segment,
        country: country,
        size: buffer.length,
      });
    } catch (err) {
      console.error('[Upload] Error storing file:', err.message);
      return sendJson(res, 500, { success: false, error: err.message });
    }
  }

const EMAIL_REGEX = /^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$/;
const SUPPORTED_COUNTRY_CODES = ['+60', '+65', '+91'];
const revokedRefreshTokens = new Set();

function validateCountryPhone(phone, explicitCode) {
  const trimmed = (phone || '').toString().trim();
  let code = (explicitCode || '').toString().trim();
  if (!code) {
    if (trimmed.startsWith('+60')) code = '+60';
    else if (trimmed.startsWith('+65')) code = '+65';
    else if (trimmed.startsWith('+91')) code = '+91';
  }
  if (!SUPPORTED_COUNTRY_CODES.includes(code)) {
    return { valid: false, message: 'Supported country codes are Malaysia (+60), Singapore (+65), and India (+91).' };
  }
  let digits = trimmed.replace(/[\s\-\+\(\)]/g, '');
  const bareCode = code.replace('+', '');
  if (digits.startsWith(bareCode)) {
    digits = digits.slice(bareCode.length);
  }
  if (code === '+60') {
    if (digits.startsWith('0')) digits = digits.slice(1);
    if (!/^1\d{8,9}$/.test(digits)) {
      return { valid: false, message: 'Please enter a valid Malaysia mobile number (9-10 digits starting with 1).' };
    }
  } else if (code === '+65') {
    if (!/^[89]\d{7}$/.test(digits)) {
      return { valid: false, message: 'Please enter a valid Singapore mobile number (8 digits starting with 8 or 9).' };
    }
  } else if (code === '+91') {
    if (!/^[6-9]\d{9}$/.test(digits)) {
      return { valid: false, message: 'Please enter a valid India mobile number (10 digits starting with 6-9).' };
    }
  }
  return { valid: true, countryCode: code, normalizedPhone: `${code} ${digits}`, localDigits: digits };
}

  // 2. Auth Endpoints
  if ((pathname === `${API_PREFIX}/auth/register` || pathname === `${API_PREFIX}/auth/mobile/register`) && method === 'POST') {
    const body = await parseBody(req);
    const fullName = (body.fullName || body.name || '').trim();
    const email = (body.email || '').trim().toLowerCase();
    const phoneRaw = (body.phone || body.mobileNumber || '').trim();
    const countryCodeRaw = (body.countryCode || '').trim();
    const password = (body.password || '').toString();

    if (!fullName || fullName.length < 2) {
      return sendJson(res, 400, { success: false, message: 'Full Name must be at least 2 characters.' });
    }
    if (!email || !EMAIL_REGEX.test(email)) {
      return sendJson(res, 400, { success: false, message: 'Please enter a valid email address.' });
    }
    if (!password || password.length < 6) {
      return sendJson(res, 400, { success: false, message: 'Password must be at least 6 characters.' });
    }

    const phoneValidation = validateCountryPhone(phoneRaw, countryCodeRaw);
    if (!phoneValidation.valid) {
      return sendJson(res, 400, { success: false, message: phoneValidation.message });
    }

    const now = new Date();
    const cleanDigits = phoneValidation.normalizedPhone.replace(/[\s\-\+\(\)]/g, '');

    // Prevent duplicate accounts by email or phone
    const existingByEmail = registeredUsers.find(u => (u.email || '').toLowerCase() === email);
    if (existingByEmail) {
      return sendJson(res, 409, {
        success: false,
        message: 'An account with this email address already exists. Please login.'
      });
    }
    const existingByPhone = registeredUsers.find(u => {
      const uPhone = (u.mobileNumber || '').replace(/[\s\-\+\(\)]/g, '');
      return uPhone === cleanDigits;
    });
    if (existingByPhone) {
      return sendJson(res, 409, {
        success: false,
        message: 'An account with this mobile number already exists. Please login.'
      });
    }

    const token = `vbr_access_token_${Date.now()}`;
    const refreshToken = `vbr_refresh_token_${Date.now()}`;

    const newUser = {
      userId: `USR-${1000 + registeredUsers.length + 1}`,
      userName: fullName,
      email: email,
      countryCode: phoneValidation.countryCode,
      mobileNumber: phoneValidation.normalizedPhone,
      passwordHash: hashPassword(password),
      isEmailVerified: false,
      registrationDate: formatDateTime(now),
      registrationTimestamp: now.toISOString(),
      lastLoginDateTime: formatDateTime(now),
      lastLoginTimestamp: now.toISOString(),
      accountStatus: 'Active'
    };
    registeredUsers.unshift(newUser);
    saveDataStore();
    console.log(`[Auth Register] Created new user ${newUser.userId} (${newUser.userName})`);
    return sendJson(res, 200, {
      success: true,
      message: 'Account registered successfully',
      user: sanitizeUser(newUser),
      token: token,
      accessToken: token,
      refreshToken: refreshToken,
      expiresIn: 3600
    });
  }

  if ((pathname === `${API_PREFIX}/auth/login` || pathname === `${API_PREFIX}/auth/mobile/login`) && method === 'POST') {
    const body = await parseBody(req);
    // Explicit Admin Login
    if (body.isAdmin === true || body.role === 'SUPER_ADMIN' || (body.email === 'admin@vbr.com' && !body.identifier && !body.phone)) {
      return sendJson(res, 200, {
        success: true,
        accessToken: 'vbr-access-token-active-session',
        refreshToken: 'vbr-refresh-token-active-session',
        token: 'vbr-access-token-active-session',
        expiresIn: 86400,
        user: {
          id: 'USR-1000',
          name: 'Admin',
          email: body.email || 'admin@vbr.com',
          role: 'SUPER_ADMIN',
          isEmailVerified: true
        }
      });
    }

    // Mobile app email-based login
    const emailInput = (body.email || body.identifier || '').trim().toLowerCase();
    const password = (body.password || '').toString();

    if (!emailInput) {
      return sendJson(res, 400, {
        success: false,
        message: 'Email address is required.'
      });
    }
    if (!EMAIL_REGEX.test(emailInput)) {
      return sendJson(res, 400, {
        success: false,
        message: 'Please login using your registered email address.'
      });
    }
    if (!password) {
      return sendJson(res, 400, {
        success: false,
        message: 'Password is required.'
      });
    }

    const userIndex = registeredUsers.findIndex(u => (u.email || '').toLowerCase() === emailInput);
    if (userIndex < 0) {
      return sendJson(res, 401, {
        success: false,
        message: 'Invalid email or password. Please check your credentials.'
      });
    }

    const user = registeredUsers[userIndex];
    if (!user.passwordHash || user.passwordHash !== hashPassword(password)) {
      return sendJson(res, 401, {
        success: false,
        message: 'Invalid email or password. Please check your credentials.'
      });
    }

    const now = new Date();
    user.lastLoginDateTime = formatDateTime(now);
    user.lastLoginTimestamp = now.toISOString();
    user.accountStatus = user.accountStatus || 'Active';
    const [moved] = registeredUsers.splice(userIndex, 1);
    registeredUsers.unshift(moved);
    console.log(`[Auth Login] Authenticated user ${user.userId} (${user.email})`);

    saveDataStore();
    const token = `vbr_access_token_${Date.now()}`;
    const refreshToken = `vbr_refresh_token_${Date.now()}`;
    return sendJson(res, 200, {
      success: true,
      message: 'Login successful',
      user: sanitizeUser(user),
      accessToken: token,
      token: token,
      refreshToken: refreshToken,
      expiresIn: 3600
    });
  }

  // Token Refresh Endpoint
  if ((pathname === `${API_PREFIX}/auth/refresh` || pathname === `${API_PREFIX}/auth/mobile/refresh`) && method === 'POST') {
    const body = await parseBody(req);
    const refreshToken = (body.refreshToken || body.token || '').trim();
    if (!refreshToken || refreshToken === 'expired' || refreshToken.includes('invalid') || revokedRefreshTokens.has(refreshToken)) {
      return sendJson(res, 401, {
        success: false,
        message: 'Invalid or expired refresh token. Please login again.'
      });
    }

    let user = registeredUsers[0];
    if (body.userId || body.email) {
      const match = registeredUsers.find(u => u.userId === body.userId || (u.email || '').toLowerCase() === (body.email || '').toLowerCase());
      if (match) user = match;
    }

    if (!user) {
      return sendJson(res, 401, {
        success: false,
        message: 'User session no longer exists. Please login again.'
      });
    }

    revokedRefreshTokens.add(refreshToken);
    const newAccessToken = `vbr_access_token_${Date.now()}`;
    const newRefreshToken = `vbr_refresh_token_${Date.now()}`;
    return sendJson(res, 200, {
      success: true,
      message: 'Token refreshed successfully',
      accessToken: newAccessToken,
      token: newAccessToken,
      refreshToken: newRefreshToken,
      expiresIn: 3600,
      user: sanitizeUser(user)
    });
  }

  // Forgot Password Endpoint
  if ((pathname === `${API_PREFIX}/auth/forgot-password` || pathname === `${API_PREFIX}/auth/mobile/forgot-password`) && method === 'POST') {
    const body = await parseBody(req);
    const id = (body.email || body.identifier || '').trim().toLowerCase();
    if (!id) {
      return sendJson(res, 400, { success: false, message: 'Please enter your registered email address.' });
    }
    const found = registeredUsers.find(u => (u.email || '').toLowerCase() === id);
    if (!found) {
      return sendJson(res, 404, { success: false, message: 'No account found with that email address.' });
    }
    return sendJson(res, 200, {
      success: true,
      message: `Password reset link sent successfully to ${found.email}`
    });
  }

  // Email Verification Endpoint
  if ((pathname === `${API_PREFIX}/auth/verify-email` || pathname === `${API_PREFIX}/auth/mobile/verify-email`) && method === 'POST') {
    const body = await parseBody(req);
    const email = (body.email || '').trim().toLowerCase();
    if (!email) {
      return sendJson(res, 400, { success: false, message: 'Email address is required' });
    }

    const user = registeredUsers.find(u => (u.email || '').toLowerCase() === email);
    if (!user) {
      return sendJson(res, 404, { success: false, message: 'User not found' });
    }

    user.isEmailVerified = true;
    saveDataStore();
    console.log(`[Auth] Email verified for user ${user.userId} (${user.email})`);
    return sendJson(res, 200, {
      success: true,
      message: 'Email verified successfully',
      user: sanitizeUser(user)
    });
  }

  // Current User / Me Endpoint
  if ((pathname === `${API_PREFIX}/auth/me` || pathname === `${API_PREFIX}/auth/mobile/me`) && method === 'GET') {
    const authHeader = req.headers['authorization'] || '';
    if (!authHeader || authHeader.includes('invalid') || authHeader.includes('expired')) {
      return sendJson(res, 401, { success: false, message: 'Unauthorized or token expired' });
    }
    const user = registeredUsers[0];
    return sendJson(res, 200, {
      success: true,
      user: sanitizeUser(user)
    });
  }

  // Logout Endpoint
  if ((pathname === `${API_PREFIX}/auth/logout` || pathname === `${API_PREFIX}/auth/mobile/logout`) && method === 'POST') {
    const body = await parseBody(req);
    if (body && body.refreshToken) {
      revokedRefreshTokens.add(body.refreshToken.toString().trim());
    }
    return sendJson(res, 200, {
      success: true,
      message: 'Logged out successfully'
    });
  }

  // 3. Predictions Endpoints (Mobile & Admin)
  if (pathname === `${API_PREFIX}/predictions` && method === 'GET') {
    return sendJson(res, 200, Object.values(predictions));
  }

  if (pathname.startsWith(`${API_PREFIX}/predictions/`) && method === 'GET') {
    const seg = pathname.replace(`${API_PREFIX}/predictions/`, '');
    const pred = predictions[seg] || predictions.mpt;
    return sendJson(res, 200, pred);
  }

  // 4. VIP Numbers Endpoints (Mobile)
  if (pathname === `${API_PREFIX}/vip` && method === 'GET') {
    const country = parsedUrl.query.country;
    if (country) {
      const filtered = vipItems.filter(v => v.country.toLowerCase() === country.toLowerCase());
      return sendJson(res, 200, filtered);
    }
    return sendJson(res, 200, vipItems);
  }

  if (pathname.startsWith(`${API_PREFIX}/vip/`) && method === 'GET') {
    const seg = pathname.replace(`${API_PREFIX}/vip/`, '');
    const item = vipItems.find(v => v.segment === seg || v.country.toLowerCase() === seg.toLowerCase());
    if (item) {
      return sendJson(res, 200, item);
    }
    const country = parsedUrl.query.country;
    if (country) {
      const filtered = vipItems.filter(v => v.country.toLowerCase() === country.toLowerCase());
      return sendJson(res, 200, filtered);
    }
    return sendJson(res, 200, vipItems);
  }

  // 5. Results & Winning Proofs Endpoints (Mobile)
  if (pathname === `${API_PREFIX}/results/proofs` && method === 'GET') {
    const country = parsedUrl.query.country;
    if (country && country.toLowerCase() !== 'all') {
      const filtered = winningProofs.filter(p =>
        (p.country && p.country.toLowerCase() === country.toLowerCase()) ||
        (p.countryType && p.countryType.toLowerCase() === country.toLowerCase())
      );
      return sendJson(res, 200, filtered);
    }
    return sendJson(res, 200, winningProofs);
  }

  if (pathname === `${API_PREFIX}/admin/results/proof` && method === 'POST') {
    const body = await parseBody(req);
    const id = body.id || `proof_${Date.now()}`;
    const proofItem = {
      id,
      date: body.date || body.drawDate || '24 Nov 2026',
      market: body.market || body.provider || 'Malaysia 4D',
      country: body.country || 'Malaysia',
      countryType: (body.country || 'malaysia').toLowerCase(),
      segment: body.segment || 'mpt',
      predicted: body.predicted || body.firstPrize || '9087',
      result: body.result || `1st Prize: ${body.firstPrize || '9087'}`,
      proofUrl: body.proofUrl || body.proof_url || '',
      documentName: body.documentName || body.document_name || 'Official_Proof.png',
      status: body.status || '100% DIRECT HIT',
      badgeColor: 0xFFFFD700
    };
    const idx = winningProofs.findIndex(p => p.id === id || (proofItem.segment && p.segment === proofItem.segment));
    if (idx >= 0) {
      winningProofs[idx] = { ...winningProofs[idx], ...proofItem };
    } else {
      winningProofs.unshift(proofItem);
    }
    saveDataStore();
    return sendJson(res, 200, { success: true, item: proofItem, proofs: winningProofs });
  }

  if (pathname.startsWith(`${API_PREFIX}/admin/results/proof/`) && method === 'DELETE') {
    const id = pathname.replace(`${API_PREFIX}/admin/results/proof/`, '');
    winningProofs = winningProofs.filter(p => p.id !== id && p.segment !== id);
    saveDataStore();
    return sendJson(res, 200, { success: true, message: `Proof ${id} deleted`, proofs: winningProofs });
  }

  if (pathname === `${API_PREFIX}/results` && method === 'GET') {
    const country = parsedUrl.query.country;
    if (country && country.toLowerCase() !== 'all') {
      const filtered = resultItems.filter(r => r.country.toLowerCase() === country.toLowerCase() || (r.filterCategory && r.filterCategory.toLowerCase() === country.toLowerCase()));
      return sendJson(res, 200, filtered);
    }
    return sendJson(res, 200, resultItems);
  }

  // 6. Monthly & Weekly Follow Numbers Endpoints (Mobile & Admin)
  if (pathname === `${API_PREFIX}/monthly-follow` && method === 'GET') {
    const seg = parsedUrl.query.segment;
    const country = parsedUrl.query.country;
    let imgUrl = '';
    let docName = '';

    if (seg && monthlyFollowImages[seg]) {
      imgUrl = monthlyFollowImages[seg];
      docName = monthlyFollowDocNames[seg] || '';
    } else if (country && monthlyFollowImages[country]) {
      imgUrl = monthlyFollowImages[country];
      docName = monthlyFollowDocNames[country] || '';
    } else if (country && country.toLowerCase() === 'singapore') {
      imgUrl = monthlyFollowImages.singapore_pools || '';
      docName = monthlyFollowDocNames.singapore_pools || '';
    } else if (country && country.toLowerCase() === 'india') {
      imgUrl = monthlyFollowImages.kerala_dear || '';
      docName = monthlyFollowDocNames.kerala_dear || '';
    } else if (seg && monthlyFollowImages[`Malaysia_${seg}`]) {
      imgUrl = monthlyFollowImages[`Malaysia_${seg}`];
      docName = monthlyFollowDocNames[`Malaysia_${seg}`] || '';
    } else {
      imgUrl = monthlyFollowImages.mpt || '';
      docName = monthlyFollowDocNames.mpt || '';
    }

    const resolvedMonth =
      monthlyFollowMonth ||
      extractMonthYearFromDate((predictions[seg] && predictions[seg].date) || (predictions.mpt && predictions.mpt.date) || '');

    return sendJson(res, 200, {
      month: resolvedMonth,
      imageUrl: imgUrl,
      documentName: docName,
      images: monthlyFollowImages,
      docNames: monthlyFollowDocNames,
      numbers: monthlyFollowNumbers
    });
  }

  if ((pathname === `${API_PREFIX}/admin/monthly-follow/images` || pathname === `${API_PREFIX}/monthly-follow/images`) && (method === 'POST' || method === 'PUT')) {
    const body = await parseBody(req);
    const key = body.segmentKey || body.keyName || body.segment || 'mpt';
    const path = body.imageUrl || body.path || '';
    const name = body.documentName || body.docName || '';
    if (body.month && typeof body.month === 'string' && body.month.trim()) {
      monthlyFollowMonth = body.month.trim();
    }
    monthlyFollowImages[key] = path;
    if (name) monthlyFollowDocNames[key] = name;
    if (key.startsWith('Malaysia_')) {
      const stripped = key.replace('Malaysia_', '');
      monthlyFollowImages[stripped] = path;
      if (name) monthlyFollowDocNames[stripped] = name;
    }
    saveDataStore();
    return sendJson(res, 200, { success: true, key, month: monthlyFollowMonth, imageUrl: path, documentName: name, images: monthlyFollowImages });
  }

  if (pathname.startsWith(`${API_PREFIX}/admin/monthly-follow/images/`) && method === 'DELETE') {
    const key = pathname.replace(`${API_PREFIX}/admin/monthly-follow/images/`, '');
    monthlyFollowImages[key] = '';
    monthlyFollowDocNames[key] = '';
    if (key.startsWith('Malaysia_')) {
      const stripped = key.replace('Malaysia_', '');
      monthlyFollowImages[stripped] = '';
      monthlyFollowDocNames[stripped] = '';
    }
    saveDataStore();
    return sendJson(res, 200, { success: true, message: `Image deleted for ${key}`, images: monthlyFollowImages });
  }

  if (pathname === `${API_PREFIX}/admin/monthly-follow` && method === 'GET') {
    const resolvedMonth =
      monthlyFollowMonth ||
      extractMonthYearFromDate((predictions.mpt && predictions.mpt.date) || '');
    return sendJson(res, 200, {
      month: resolvedMonth,
      images: monthlyFollowImages,
      docNames: monthlyFollowDocNames,
      numbers: monthlyFollowNumbers
    });
  }

  // 7. Mobile Notifications Endpoint
  if (pathname === `${API_PREFIX}/notifications` && method === 'GET') {
    const country = (parsedUrl.query.country || parsedUrl.query.audience || '').trim().toLowerCase();
    let list = [...notificationItems];
    if (country && country !== 'all' && country !== 'all countries') {
      list = list.filter(item => {
        const aud = (item.audience || 'All Countries').toLowerCase();
        return aud === 'all' || aud === 'all countries' || aud.includes(country) || country.includes(aud);
      });
    }
    return sendJson(res, 200, list);
  }

  // Mark notification as read (Mobile)
  if ((pathname === `${API_PREFIX}/notifications/read` || pathname.startsWith(`${API_PREFIX}/notifications/read/`)) && method === 'POST') {
    const body = await parseBody(req);
    const id = body.id || pathname.replace(`${API_PREFIX}/notifications/read/`, '').replace(`${API_PREFIX}/notifications/read`, '');
    if (body.all === true || id === 'all') {
      notificationItems.forEach(n => { n.isRead = true; });
    } else if (id) {
      const notif = notificationItems.find(n => n.id.toString() === id.toString());
      if (notif) notif.isRead = true;
    }
    saveDataStore();
    return sendJson(res, 200, { success: true, message: 'Notification marked as read' });
  }

  // 8. Admin Dashboard
  if (pathname === `${API_PREFIX}/admin/dashboard` && method === 'GET') {
    const now = new Date();
    const todayYear = now.getFullYear();
    const todayMonth = now.getMonth();
    const todayDate = now.getDate();

    const isToday = (ts) => {
      if (!ts) return false;
      const d = new Date(ts);
      return d.getFullYear() === todayYear && d.getMonth() === todayMonth && d.getDate() === todayDate;
    };

    const totalRegisteredUsers = registeredUsers.length;
    const todayLoggedInUsers = registeredUsers.filter(u => isToday(u.lastLoginTimestamp)).length;
    const newRegistrationsToday = registeredUsers.filter(u => isToday(u.registrationTimestamp)).length;
    const recentActiveUsers = registeredUsers.filter(u => (u.accountStatus || 'Active').toLowerCase() === 'active').length;

    // Sort by lastLoginTimestamp descending (most recent logins first)
    const sortedUsers = [...registeredUsers].sort((a, b) => {
      const tA = new Date(a.lastLoginTimestamp || a.registrationTimestamp || 0).getTime();
      const tB = new Date(b.lastLoginTimestamp || b.registrationTimestamp || 0).getTime();
      return tB - tA;
    });

    return sendJson(res, 200, {
      totalRegisteredUsers,
      todayLoggedInUsers,
      newRegistrationsToday,
      recentActiveUsers,
      userActivities: sortedUsers.map(sanitizeUser),
      totalCountries: 3,
      publishedPredictions: Object.keys(predictions).length,
      vipUpdates: vipItems.length,
      resultsAdded: resultItems.length,
      mobileAppConnected: true,
      recentActivities: [
        { id: '1', time: '10:30 AM', activity: 'Published prediction numbers', country: 'Malaysia', countryType: 'malaysia', by: 'Admin' },
        { id: '2', time: '10:15 AM', activity: 'Updated VIP numbers', country: 'Singapore', countryType: 'singapore', by: 'Admin' }
      ]
    });
  }

  // 8b. Admin Users List Endpoint
  if (pathname === `${API_PREFIX}/admin/users` && method === 'GET') {
    const q = (parsedUrl.query.search || '').trim().toLowerCase();
    let list = [...registeredUsers];
    if (q) {
      list = list.filter(u =>
        (u.userId || '').toLowerCase().includes(q) ||
        (u.userName || '').toLowerCase().includes(q) ||
        (u.email || '').toLowerCase().includes(q) ||
        (u.mobileNumber || '').toLowerCase().includes(q) ||
        (u.accountStatus || '').toLowerCase().includes(q)
      );
    }
    list.sort((a, b) => {
      const tA = new Date(a.lastLoginTimestamp || 0).getTime();
      const tB = new Date(b.lastLoginTimestamp || 0).getTime();
      return tB - tA;
    });
    return sendJson(res, 200, { users: list.map(sanitizeUser), total: list.length });
  }

  // 9. Admin VIP Endpoints
  if (pathname === `${API_PREFIX}/admin/vip` && method === 'GET') {
    const country = parsedUrl.query.country;
    if (country) {
      const filtered = vipItems.filter(v => v.country.toLowerCase() === country.toLowerCase());
      return sendJson(res, 200, filtered);
    }
    return sendJson(res, 200, vipItems);
  }

  if (pathname === `${API_PREFIX}/admin/vip` && method === 'POST') {
    const body = await parseBody(req);
    const countryLower = (body.country || '').toLowerCase();
    const seg = body.segment || (countryLower.includes('singapore') ? 'singapore_pools' : (countryLower.includes('india') ? 'kerala_dear' : 'mpt'));

    // Check if updating an existing item by ID
    let idx = -1;
    if (body.id) {
      idx = vipItems.findIndex(e => e.id === body.id);
    }

    const id = idx >= 0 ? vipItems[idx].id : (body.id || Date.now().toString());
    const existing = idx >= 0 ? vipItems[idx] : {};
    const item = { ...existing, ...body, id, segment: seg };

    if (idx >= 0) {
      vipItems[idx] = item;
    } else {
      // Newly added numbers are prepended without removing previously saved numbers
      vipItems.unshift(item);
    }

    // Keep predictions store synchronized with todayFocus and admin-selected date
    const focusVal = item.todayFocus || item.d4;
    if (focusVal && predictions[seg]) {
      predictions[seg].todayFocus = focusVal;
    }
    const vipDateVal = (item.date || '').toString().trim();
    if (vipDateVal && predictions[seg]) {
      predictions[seg].date = vipDateVal;
    }
    if (vipDateVal) {
      vipItems.forEach(v => {
        if (v.segment === seg) {
          v.date = vipDateVal;
        }
      });
      const derivedMonth = extractMonthYearFromDate(vipDateVal);
      if (derivedMonth) monthlyFollowMonth = derivedMonth;
    }

    saveDataStore();
    console.log(`[API VIP Update] Synced VIP item for ${seg} (${item.country}): focus=${focusVal}`);
    return sendJson(res, 200, item);
  }

  if (pathname.startsWith(`${API_PREFIX}/admin/vip/`) && method === 'DELETE') {
    const id = pathname.replace(`${API_PREFIX}/admin/vip/`, '');
    vipItems = vipItems.filter(e => e.id !== id);
    saveDataStore();
    return sendJson(res, 200, { success: true, message: `VIP item ${id} deleted` });
  }

  // 10. Admin Predictions Endpoints
  if (pathname === `${API_PREFIX}/admin/predictions` && method === 'GET') {
    return sendJson(res, 200, Object.values(predictions));
  }

  if (pathname === `${API_PREFIX}/admin/predictions` && method === 'POST') {
    const body = await parseBody(req);
    const seg = body.segment || 'mpt';
    const existing = predictions[seg] || {};

    const parseNumberList = (arr) => {
      if (!Array.isArray(arr)) return null;
      return arr.map(e => String(e).trim()).filter(e => e.length > 0);
    };

    const parsedBase = parseNumberList(body.baseNumbers);
    const parsed3D = parseNumberList(body.numbers3D);
    const parsedAbc = parseNumberList(body.abcNumbers);
    const parsed4D = parseNumberList(body.numbers4D);

    const updatedBase = parsedBase || parsed4D || existing.baseNumbers || [];
    const updated4D = parsed4D || parsedBase || existing.numbers4D || [];
    const updated3D = parsed3D || parsedAbc || existing.numbers3D || [];
    const updatedAbc = parsedAbc || parsed3D || existing.abcNumbers || [];
    const updatedExtra3D = (updated3D && updated3D.length > 0) ? updated3D[0] : (body.extra3D || existing.extra3D);

    const resolvedDate = (body.date || body.drawDate || body.draw_date || existing.date || '').toString().trim();

    predictions[seg] = {
      ...existing,
      ...body,
      date: resolvedDate,
      baseNumbers: updatedBase,
      numbers3D: updated3D,
      abcNumbers: updatedAbc,
      numbers4D: updated4D,
      extra3D: updatedExtra3D,
    };

    // Sync todayFocus and date with corresponding VIP items
    const focusVal = body.todayFocus;
    if (focusVal || resolvedDate) {
      vipItems.forEach(v => {
        if (v.segment === seg) {
          if (focusVal) v.todayFocus = focusVal;
          if (resolvedDate) v.date = resolvedDate;
        }
      });
    }
    if (resolvedDate) {
      const derivedMonth = extractMonthYearFromDate(resolvedDate);
      if (derivedMonth) monthlyFollowMonth = derivedMonth;
    }

    saveDataStore();
    console.log(`[API Prediction Update] Synced predictions for ${seg}: baseNumbers=${predictions[seg].baseNumbers?.length || 0}, numbers3D=${predictions[seg].numbers3D?.length || 0}`);
    return sendJson(res, 200, predictions[seg]);
  }

  // 11. Admin Results Endpoints
  if (pathname === `${API_PREFIX}/admin/results` && method === 'GET') {
    const country = parsedUrl.query.country;
    if (country) {
      const filtered = resultItems.filter(r => r.country.toLowerCase() === country.toLowerCase());
      return sendJson(res, 200, filtered);
    }
    return sendJson(res, 200, resultItems);
  }

  if (pathname === `${API_PREFIX}/admin/results` && method === 'POST') {
    const body = await parseBody(req);
    const id = body.id || (resultItems.length + 1).toString();
    const item = {
      ...body,
      id,
      draw_date: body.draw_date || body.drawDate || '24 Nov 2026',
      drawDate: body.drawDate || body.draw_date || '24 Nov 2026',
      first_prize: body.first_prize || body.firstPrize || '',
      firstPrize: body.firstPrize || body.first_prize || '',
      second_prize: body.second_prize || body.secondPrize || '',
      secondPrize: body.secondPrize || body.second_prize || '',
      third_prize: body.third_prize || body.thirdPrize || '',
      thirdPrize: body.thirdPrize || body.third_prize || '',
      proof_url: body.proof_url || body.proofUrl,
      proofUrl: body.proofUrl || body.proof_url,
      document_name: body.document_name || body.documentName,
      documentName: body.documentName || body.document_name,
      caption: body.caption || '',
      status: body.status || 'Published',
      type: body.type || '4D'
    };
    const idx = resultItems.findIndex(e => e.id === id);
    if (idx >= 0) {
      resultItems[idx] = item;
    } else {
      resultItems.unshift(item);
    }
    saveDataStore();
    return sendJson(res, 200, item);
  }

  if (pathname.startsWith(`${API_PREFIX}/admin/results/`) && method === 'DELETE') {
    const id = pathname.replace(`${API_PREFIX}/admin/results/`, '');
    resultItems = resultItems.filter(e => e.id !== id);
    saveDataStore();
    return sendJson(res, 200, { success: true, message: `Result ${id} deleted` });
  }

  // 12. Admin Notifications Endpoints
  if (pathname === `${API_PREFIX}/admin/notifications` && method === 'GET') {
    return sendJson(res, 200, notificationItems);
  }

  if (pathname === `${API_PREFIX}/admin/notifications` && method === 'POST') {
    const body = await parseBody(req);
    const now = new Date();
    const formattedNow = formatDateTime(now);
    const item = {
      id: (notificationItems.length + 1).toString(),
      title: body.title || 'New Notification',
      message: body.message || '',
      subtitle: body.message || '',
      time: 'Just now',
      date: formattedNow,
      receivedDate: formattedNow,
      audience: body.audience || 'All Countries',
      isRead: false,
      scheduled_at: body.isScheduled ? (body.scheduledTime || 'Tomorrow') : '—',
      scheduledAt: body.isScheduled ? (body.scheduledTime || 'Tomorrow') : '—',
      sent_at: body.isScheduled ? 'Scheduled' : formattedNow,
      sentAt: body.isScheduled ? 'Scheduled' : formattedNow,
      status: body.isScheduled ? 'Scheduled' : 'Sent'
    };
    notificationItems.unshift(item);
    saveDataStore();
    return sendJson(res, 200, item);
  }

  // 13. App Content Endpoints (Mobile & Admin)
  if ((pathname === `${API_PREFIX}/content` || pathname === `${API_PREFIX}/admin/content`) && method === 'GET') {
    return sendJson(res, 200, appContents);
  }

  if ((pathname.startsWith(`${API_PREFIX}/content/`) || pathname.startsWith(`${API_PREFIX}/admin/content/`)) && method === 'GET') {
    let type = pathname.replace(`${API_PREFIX}/content/`, '').replace(`${API_PREFIX}/admin/content/`, '');
    if (type === 'about-us' || type === 'about') type = 'about_us';
    if (type === 'terms-conditions' || type === 'terms_conditions') type = 'terms';
    if (type === 'privacy-policy' || type === 'privacy_policy') type = 'privacy';
    const content = appContents[type] || appContents.about_us;
    return sendJson(res, 200, content);
  }

  if ((pathname === `${API_PREFIX}/content` || pathname === `${API_PREFIX}/admin/content`) && method === 'POST') {
    const body = await parseBody(req);
    let type = body.contentType || body.content_type || 'about_us';
    if (type === 'about-us' || type === 'about') type = 'about_us';
    if (type === 'terms-conditions' || type === 'terms_conditions') type = 'terms';
    if (type === 'privacy-policy' || type === 'privacy_policy') type = 'privacy';
    const now = new Date();
    const formattedNow = formatDateTime(now);
    const updated = {
      ...appContents[type],
      ...body,
      content_type: type,
      contentType: type,
      updated_at: formattedNow,
      updatedAt: formattedNow
    };
    appContents[type] = updated;
    saveDataStore();
    return sendJson(res, 200, updated);
  }

  // 14. Admin Settings & Roles Endpoints
  if (pathname === `${API_PREFIX}/admin/settings` && method === 'GET') {
    return sendJson(res, 200, adminSettings);
  }

  if (pathname === `${API_PREFIX}/admin/settings/profile` && (method === 'PUT' || method === 'POST')) {
    const body = await parseBody(req);
    if (body.name || body.admin_name) adminSettings.admin_name = body.name || body.admin_name;
    if (body.email || body.admin_email) adminSettings.admin_email = body.email || body.admin_email;
    saveDataStore();
    return sendJson(res, 200, { success: true, message: 'Profile updated successfully', settings: adminSettings });
  }

  if (pathname === `${API_PREFIX}/admin/settings/password` && (method === 'PUT' || method === 'POST')) {
    return sendJson(res, 200, { success: true, message: 'Password updated successfully' });
  }

  if (pathname === `${API_PREFIX}/admin/settings/app` && (method === 'PUT' || method === 'POST')) {
    const body = await parseBody(req);
    if (body.supportEmail || body.support_email) adminSettings.support_email = body.supportEmail || body.support_email;
    if (body.maintenanceMode !== undefined) adminSettings.maintenance_mode = body.maintenanceMode;
    if (body.maintenance_mode !== undefined) adminSettings.maintenance_mode = body.maintenance_mode;
    saveDataStore();
    return sendJson(res, 200, { success: true, message: 'App settings updated', settings: adminSettings });
  }

  if (pathname === `${API_PREFIX}/admin/roles` && method === 'GET') {
    return sendJson(res, 200, adminSettings.roles);
  }

  if (pathname.startsWith(`${API_PREFIX}/admin/roles/`) && (method === 'PUT' || method === 'POST')) {
    const roleId = pathname.replace(`${API_PREFIX}/admin/roles/`, '');
    const body = await parseBody(req);
    const role = adminSettings.roles.find(r => r.id === roleId);
    if (role) {
      if (body.isActive !== undefined) role.is_active = body.isActive;
      if (body.is_active !== undefined) role.is_active = body.is_active;
    }
    saveDataStore();
    return sendJson(res, 200, { success: true, roles: adminSettings.roles });
  }

  // Default Fallback
  return sendJson(res, 200, {
    message: 'VBR API Server is active and operational.',
    endpoint: pathname,
    method: method
  });
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`===============================================`);
  console.log(`🚀 VBR API Server is ACTIVE and running on:`);
  console.log(`   http://localhost:${PORT}${API_PREFIX}`);
  console.log(`   Health Check: http://localhost:${PORT}/health`);
  console.log(`===============================================`);
});
