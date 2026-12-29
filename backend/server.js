const http = require('http');
const fs = require('fs');
const path = require('path');
const crypto = require('crypto');

const PORT = process.env.PORT || 8080;
const DATA_FILE = path.join(__dirname, 'data.json');

const SEED_PRODUCTS = [
  {
    id: 'arabika-gayo',
    name: 'Arabika Gayo',
    origin: 'Gayo, Aceh, Indonesia',
    grade: 'Grade 1',
    category: 'bijiKopi',
    pricePerKg: 135000,
    stockKg: 250,
    description:
      'Biji kopi Arabika dataran tinggi Gayo dengan karakter clean, aroma rempah lembut, dan body seimbang. Cocok untuk espresso blend maupun filter kedai kopi.',
    availableRoasts: ['Green Bean', 'Light', 'Medium', 'Dark'],
    availablePackSizesKg: [1, 5, 10, 25],
    rating: 4.8,
    isFeatured: true,
  },
  {
    id: 'robusta-lampung',
    name: 'Robusta Lampung',
    origin: 'Lampung Barat, Indonesia',
    grade: 'Grade 1',
    category: 'bijiKopi',
    pricePerKg: 98000,
    stockKg: 400,
    description:
      'Robusta pilihan dengan crema tebal, cita rasa cokelat hitam, dan kadar kafein kuat. Ideal untuk menu kopi susu kekinian.',
    availableRoasts: ['Green Bean', 'Medium', 'Dark'],
    availablePackSizesKg: [1, 5, 10, 25],
    rating: 4.7,
    isFeatured: true,
  },
  {
    id: 'arabika-kintamani',
    name: 'Arabika Kintamani',
    origin: 'Kintamani, Bali, Indonesia',
    grade: 'Specialty',
    category: 'roasted',
    pricePerKg: 128000,
    stockKg: 180,
    description:
      'Kopi sangrai asal Kintamani dengan sentuhan citrus segar dan manis karamel. Disangrai harian dalam batch kecil untuk menjaga kesegaran.',
    availableRoasts: ['Light', 'Medium', 'Dark'],
    availablePackSizesKg: [1, 5, 10],
    rating: 4.9,
    isFeatured: true,
  },
  {
    id: 'house-blend-bubuk',
    name: 'Kopi Bubuk House Blend',
    origin: 'Blend Aceh & Jawa',
    grade: 'Commercial',
    category: 'bubuk',
    pricePerKg: 85000,
    stockKg: 300,
    description:
      'Racikan kopi bubuk siap seduh untuk kebutuhan kafe, hotel, dan katering dengan konsistensi rasa stabil.',
    availableRoasts: ['Medium', 'Dark'],
    availablePackSizesKg: [1, 5, 10, 25],
    rating: 4.6,
    isFeatured: false,
  },
  {
    id: 'arabika-toraja',
    name: 'Arabika Toraja Sapan',
    origin: 'Tana Toraja, Sulawesi Selatan',
    grade: 'Specialty',
    category: 'roasted',
    pricePerKg: 145000,
    stockKg: 120,
    description:
      'Profil rasa herbal manis, kakao, dan keasaman rendah. Sangat diminati untuk sajian manual brew V60 dan tubruk premium.',
    availableRoasts: ['Light', 'Medium'],
    availablePackSizesKg: [1, 5, 10],
    rating: 4.9,
    isFeatured: false,
  },
  {
    id: 'paper-filter-v60',
    name: 'Filter Kertas V60 (Paket Grosir)',
    origin: 'Perlengkapan Seduh',
    grade: 'Size 02 · 1000 lbr',
    category: 'equipment',
    pricePerKg: 110000,
    stockKg: 90,
    description:
      'Paket grosir kertas saring ukuran 02 untuk operasional kedai kopi harian.',
    availableRoasts: ['Standar'],
    availablePackSizesKg: [1, 5, 10],
    rating: 4.7,
    isFeatured: false,
  },
];

function loadDb() {
  if (!fs.existsSync(DATA_FILE)) {
    const initial = { users: [], tokens: {}, orders: [] };
    fs.writeFileSync(DATA_FILE, JSON.stringify(initial, null, 2));
    return initial;
  }
  return JSON.parse(fs.readFileSync(DATA_FILE, 'utf8'));
}

function saveDb(db) {
  fs.writeFileSync(DATA_FILE, JSON.stringify(db, null, 2));
}

function hashPassword(password, salt = crypto.randomBytes(16).toString('hex')) {
  const hash = crypto.scryptSync(password, salt, 64).toString('hex');
  return `${salt}:${hash}`;
}

function verifyPassword(password, stored) {
  const [salt, originalHash] = stored.split(':');
  const hash = crypto.scryptSync(password, salt, 64).toString('hex');
  return crypto.timingSafeEqual(
    Buffer.from(hash, 'hex'),
    Buffer.from(originalHash, 'hex')
  );
}

function sendJson(res, status, payload) {
  res.writeHead(status, {
    'Content-Type': 'application/json; charset=utf-8',
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Methods': 'GET, POST, DELETE, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization',
  });
  res.end(JSON.stringify(payload));
}

function parseBody(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (chunk) => {
      raw += chunk;
      if (raw.length > 1e6) {
        reject(new Error('Payload terlalu besar'));
      }
    });
    req.on('end', () => {
      if (!raw.trim()) return resolve({});
      try {
        resolve(JSON.parse(raw));
      } catch {
        reject(new Error('JSON tidak valid'));
      }
    });
    req.on('error', reject);
  });
}

function authenticate(req, db) {
  const header = req.headers['authorization'] || '';
  if (!header.startsWith('Bearer ')) return null;
  const token = header.slice(7).trim();
  const userId = db.tokens[token];
  if (!userId) return null;
  return db.users.find((u) => u.id === userId) || null;
}

const server = http.createServer(async (req, res) => {
  if (req.method === 'OPTIONS') {
    return sendJson(res, 204, {});
  }

  const url = new URL(req.url, `http://${req.headers.host}`);
  const pathname = url.pathname;
  const db = loadDb();

  try {
    if (req.method === 'GET' && pathname === '/health') {
      return sendJson(res, 200, { status: 'ok', time: new Date().toISOString() });
    }

    if (req.method === 'POST' && pathname === '/auth/register') {
      const body = await parseBody(req);
      const businessName = String(body.businessName || '').trim();
      const email = String(body.email || '').trim().toLowerCase();
      const password = String(body.password || '');

      if (businessName.length < 3) {
        return sendJson(res, 400, {
          message: 'Nama bisnis minimal 3 karakter.',
        });
      }
      if (!email.includes('@') || email.length < 5) {
        return sendJson(res, 400, { message: 'Format email tidak valid.' });
      }
      if (password.length < 6) {
        return sendJson(res, 400, { message: 'Password minimal 6 karakter.' });
      }
      if (db.users.some((u) => u.email === email)) {
        return sendJson(res, 409, { message: 'Email sudah terdaftar.' });
      }

      const user = {
        id: `usr_${crypto.randomUUID().slice(0, 8)}`,
        businessName,
        email,
        passwordHash: hashPassword(password),
      };
      const token = crypto.randomBytes(24).toString('hex');
      db.users.push(user);
      db.tokens[token] = user.id;
      saveDb(db);

      return sendJson(res, 201, {
        token,
        user: {
          id: user.id,
          businessName: user.businessName,
          email: user.email,
        },
      });
    }

    if (req.method === 'POST' && pathname === '/auth/login') {
      const body = await parseBody(req);
      const email = String(body.email || '').trim().toLowerCase();
      const password = String(body.password || '');

      const user = db.users.find((u) => u.email === email);
      if (!user || !verifyPassword(password, user.passwordHash)) {
        return sendJson(res, 401, {
          message: 'Email atau password salah.',
        });
      }

      const token = crypto.randomBytes(24).toString('hex');
      db.tokens[token] = user.id;
      saveDb(db);

      return sendJson(res, 200, {
        token,
        user: {
          id: user.id,
          businessName: user.businessName,
          email: user.email,
        },
      });
    }

    if (req.method === 'GET' && pathname === '/products') {
      return sendJson(res, 200, { products: SEED_PRODUCTS });
    }

    if (pathname === '/orders' || pathname.startsWith('/orders/')) {
      const user = authenticate(req, db);
      if (!user) {
        return sendJson(res, 401, {
          message: 'Sesi tidak valid atau telah berakhir. Silakan masuk ulang.',
        });
      }

      if (req.method === 'GET' && pathname === '/orders') {
        const userOrders = db.orders.filter((o) => o.userId === user.id);
        return sendJson(res, 200, { orders: userOrders });
      }

      if (req.method === 'POST' && pathname === '/orders') {
        const body = await parseBody(req);
        const recipientName = String(body.recipientName || '').trim();
        const shippingAddress = String(body.shippingAddress || '').trim();
        const items = Array.isArray(body.items) ? body.items : [];

        if (recipientName.length < 3) {
          return sendJson(res, 400, {
            message: 'Nama penerima ditolak server (minimal 3 karakter).',
          });
        }
        if (shippingAddress.length < 10) {
          return sendJson(res, 400, {
            message: 'Alamat pengiriman ditolak server (minimal 10 karakter).',
          });
        }
        if (items.length === 0) {
          return sendJson(res, 400, {
            message: 'Pesanan harus memiliki minimal 1 item.',
          });
        }

        const totalKg = items.reduce((s, it) => s + Number(it.totalKg || 0), 0);
        const totalPrice = items.reduce(
          (s, it) => s + Number(it.subtotal || 0),
          0
        );
        const now = new Date();
        const pad = (n) => String(n).padStart(2, '0');
        const createdDateLabel = `${pad(now.getDate())}/${pad(
          now.getMonth() + 1
        )}/${now.getFullYear()}`;

        const order = {
          id:
            body.id ||
            `ORD-${String(now.getFullYear()).slice(-2)}${pad(
              now.getMonth() + 1
            )}${pad(now.getDate())}-${crypto
              .randomBytes(2)
              .toString('hex')
              .toUpperCase()}`,
          userId: user.id,
          createdDateLabel,
          recipientName,
          shippingAddress,
          notes: String(body.notes || '').trim(),
          locationLabel: String(body.locationLabel || '').trim(),
          attachmentName: String(body.attachmentName || '').trim(),
          items,
          totalKg,
          totalPrice,
          status: 'diproses',
          currentStepIndex: 2,
          isPendingSync: false,
        };

        const existingIdx = db.orders.findIndex(
          (o) => o.id === order.id && o.userId === user.id
        );
        if (existingIdx >= 0) {
          db.orders[existingIdx] = order;
        } else {
          db.orders.unshift(order);
        }
        saveDb(db);
        return sendJson(res, 201, { order });
      }

      if (req.method === 'DELETE' && pathname.startsWith('/orders/')) {
        const orderId = decodeURIComponent(pathname.slice('/orders/'.length));
        const idx = db.orders.findIndex(
          (o) => o.id === orderId && o.userId === user.id
        );
        if (idx < 0) {
          return sendJson(res, 404, { message: 'Pesanan tidak ditemukan.' });
        }
        db.orders.splice(idx, 1);
        saveDb(db);
        return sendJson(res, 200, { deletedId: orderId });
      }
    }

    return sendJson(res, 404, { message: 'Endpoint tidak ditemukan.' });
  } catch (err) {
    return sendJson(res, 400, {
      message: err.message || 'Permintaan tidak dapat diproses.',
    });
  }
});

server.listen(PORT, '0.0.0.0', () => {
  console.log(`Coffee Supply REST API running at http://127.0.0.1:${PORT}`);
});
