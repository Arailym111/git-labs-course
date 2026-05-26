// Authentication module — Лабораторная работа №1

// --- Коммит 1: базовая структура ---
function login(username, password) {
  if (!username || !password) {
    throw new Error('Username and password are required');
  }
  console.log(`Logging in user: ${username}`);
  return { success: true, user: username };
}

function logout() {
  console.log('User logged out');
  return { success: true };
}

// --- Коммит 2: добавь эти функции ---
function register(username, email, password) {
  if (!username || !email || !password) {
    throw new Error('All fields are required');
  }
  console.log(`Registering user: ${username} (${email})`);
  return { success: true, user: { username, email } };
}

function resetPassword(email) {
  console.log(`Password reset link sent to: ${email}`);
  return { success: true };
}

module.exports = { login, logout, register, resetPassword };
