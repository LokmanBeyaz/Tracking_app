const test = require('node:test');
const assert = require('node:assert/strict');
const jwt = require('jsonwebtoken');
const bcrypt = require('bcryptjs');

const env = require('../src/config/env');
const { protect } = require('../src/middleware/authMiddleware');
const scraperService = require('../src/services/scraperService');

test('ScraperService._parsePrice parses Turkish and international price strings', () => {
    assert.equal(scraperService._parsePrice('39.490,50 TL'), 39490.5);
    assert.equal(scraperService._parsePrice('1.299,90 ₺'), 1299.9);
    assert.equal(scraperService._parsePrice('44.999,00 TL 42.929,05 TL'), 42929.05);
    assert.equal(scraperService._parsePrice('15.500'), 15500);
    assert.equal(scraperService._parsePrice('15.50'), 15.5);
    assert.equal(scraperService._parsePrice(''), 0);
    assert.equal(scraperService._parsePrice(null), 0);
});

test('authMiddleware.protect rejects missing Bearer token', () => {
    let statusCode = null;
    let body = null;
    let nextCalled = false;

    const req = { headers: {} };
    const res = {
        status(code) {
            statusCode = code;
            return this;
        },
        json(payload) {
            body = payload;
            return this;
        },
    };

    protect(req, res, () => {
        nextCalled = true;
    });

    assert.equal(nextCalled, false);
    assert.equal(statusCode, 401);
    assert.ok(body?.message);
});

test('authMiddleware.protect accepts a valid JWT and attaches req.user', () => {
    const token = jwt.sign({ id: 42, email: 'user@example.com' }, env.jwtSecret, { expiresIn: '1h' });
    let nextCalled = false;

    const req = { headers: { authorization: `Bearer ${token}` } };
    const res = {
        status() {
            throw new Error('Unexpected error status');
        },
    };

    protect(req, res, () => {
        nextCalled = true;
    });

    assert.equal(nextCalled, true);
    assert.equal(req.user.id, 42);
    assert.equal(req.user.email, 'user@example.com');
});

test('bcryptjs hashes and verifies passwords correctly', async () => {
    const hash = await bcrypt.hash('Sup3rSecret!', 10);
    assert.notEqual(hash, 'Sup3rSecret!');
    assert.equal(await bcrypt.compare('Sup3rSecret!', hash), true);
    assert.equal(await bcrypt.compare('wrong-password', hash), false);
});
