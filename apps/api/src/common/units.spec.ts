// Unit conversion tests — critical for shopping list and future nutrition planning correctness.

import { fromGrams, normalizeIngredientName, toGrams } from './units';

describe('units', () => {
  describe('normalizeIngredientName', () => {
    it('lowercases and collapses extra whitespace', () => {
      expect(normalizeIngredientName('  Молоко   Коровье ')).toBe('молоко коровье');
    });
  });

  describe('toGrams', () => {
    it('passes grams through unchanged', () => {
      expect(toGrams('сыр', 200, 'g')).toBe(200);
    });

    it('treats milliliters as grams (density ≈ 1)', () => {
      expect(toGrams('молоко', 500, 'ml')).toBe(500);
    });

    it('converts pieces using average product weight', () => {
      // egg ≈ 60 g
      expect(toGrams('яйцо', 4, 'pcs')).toBe(240);
      // onion ≈ 150 g
      expect(toGrams('лук', 2, 'pcs')).toBe(300);
    });

    it('uses the fallback weight for unknown products', () => {
      expect(toGrams('загадочный продукт', 2, 'pcs')).toBe(200);
    });
  });

  describe('fromGrams', () => {
    it('converts back for a known product', () => {
      // 240 g of eggs = 4 pcs
      expect(fromGrams('яйцо', 240, 'pcs')).toBe(4);
    });

    it('rounds grams to whole numbers', () => {
      expect(fromGrams('сыр', 150.6, 'g')).toBe(151);
    });
  });

  describe('toGrams ↔ fromGrams', () => {
    it('round-trip conversion preserves the quantity', () => {
      const grams = toGrams('помидор', 3, 'pcs'); // 360
      expect(fromGrams('помидор', grams, 'pcs')).toBe(3);
    });
  });
});
