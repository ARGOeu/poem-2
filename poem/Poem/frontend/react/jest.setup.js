const { TextDecoder, TextEncoder } = require('node:util');

// React Router uses these Web APIs, which Jest's jsdom does not provide.
globalThis.TextDecoder ??= TextDecoder;
globalThis.TextEncoder ??= TextEncoder;
