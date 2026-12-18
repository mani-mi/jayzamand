/**
 * Jest Configuration
 * تنظیمات تست با Jest
 */

module.exports = {
  // محیط اجرا
  testEnvironment: 'node',

  // پوشه‌های ignore
  testPathIgnorePatterns: [
    '/node_modules/',
    '/build/',
    '/dist/'
  ],

  // فایل‌های ignore برای coverage
  coveragePathIgnorePatterns: [
    '/node_modules/',
    '/tests/',
    '/scripts/',
    'jest.config.js',
    'ecosystem.config.js'
  ],

  // Setup files
  setupFilesAfterEnv: ['<rootDir>/tests/setup.js'],

  // Coverage thresholds (اختیاری - می‌توانید uncomment کنید)
  // coverageThreshold: {
  //   global: {
  //     branches: 80,
  //     functions: 80,
  //     lines: 80,
  //     statements: 80
  //   }
  // },

  // Reporters
  coverageReporters: ['text', 'lcov', 'html'],

  // Test timeout (10 seconds)
  testTimeout: 10000,

  // Verbose output
  verbose: true,

  // Clear mocks between tests
  clearMocks: true,

  // Collect coverage از کجا
  collectCoverageFrom: [
    'routes/**/*.js',
    'services/**/*.js',
    'middleware/**/*.js',
    'jobs/**/*.js',
    '!**/node_modules/**'
  ]
};
