/**
 * ESLint Configuration
 * تنظیمات linting برای کد JavaScript
 */

module.exports = {
  env: {
    node: true,
    es2021: true,
    jest: true
  },
  extends: [
    'airbnb-base'
  ],
  parserOptions: {
    ecmaVersion: 'latest',
    sourceType: 'module'
  },
  rules: {
    // راحت‌تر کردن قوانین برای development
    'no-console': 'off', // console.log مجاز
    'no-unused-vars': ['warn', { argsIgnorePattern: '^_' }],
    'consistent-return': 'off',
    'no-underscore-dangle': 'off',
    'max-len': ['warn', { code: 120, ignoreComments: true }],
    'comma-dangle': ['error', 'never'],
    'arrow-parens': ['error', 'as-needed'],
    'object-curly-newline': 'off',
    'no-param-reassign': ['error', { props: false }],
    'prefer-destructuring': 'off',
    'no-await-in-loop': 'off',
    'no-restricted-syntax': 'off',
    'import/no-extraneous-dependencies': ['error', { devDependencies: true }]
  }
};
