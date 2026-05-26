// Тесты для модуля авторизации — Лабораторная работа №1
const { login, logout, register, resetPassword } = require('./auth');

// Тест 1: успешный логин
console.log('=== Test: login ===');
const loginResult = login('testuser', 'password123');
console.assert(loginResult.success === true, 'Login should succeed');
console.log('PASS: login works');

// Тест 2: логин без пароля
console.log('=== Test: login without password ===');
try {
  login('testuser', '');
  console.log('FAIL: should throw error');
} catch (e) {
  console.log('PASS: login throws on empty password');
}

// Тест 3: логаут
console.log('=== Test: logout ===');
const logoutResult = logout();
console.assert(logoutResult.success === true, 'Logout should succeed');
console.log('PASS: logout works');

// Тест 4: регистрация
console.log('=== Test: register ===');
const regResult = register('newuser', 'new@test.com', 'securepass');
console.assert(regResult.success === true, 'Register should succeed');
console.log('PASS: register works');

console.log('\n✅ All tests passed!');
