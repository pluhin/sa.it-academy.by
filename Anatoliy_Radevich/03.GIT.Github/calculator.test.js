const test = require('node:test');
const assert = require('node:assert/strict');
const { add, subtract, multiply, divide } = require('./calculator');

test('adds two numbers correctly', () => {
  assert.equal(add(2, 3), 5);
  assert.equal(add(-1, 1), 0);
});

test('subtracts two numbers correctly', () => {
  assert.equal(subtract(5, 3), 2);
  assert.equal(subtract(0, 4), -4);
});

test('multiplies two numbers correctly', () => {
  assert.equal(multiply(3, 4), 12);
  assert.equal(multiply(-2, 5), -10);
  assert.equal(multiply(0, 100), 0);
});

test('divides two numbers correctly', () => {
  assert.equal(divide(10, 2), 5);
  assert.equal(divide(-9, 3), -3);
});

test('throws an error when dividing by zero', () => {
  assert.throws(() => divide(10, 0), {
    message: 'Division by zero is not allowed'
  });
});
