// Unit utilities: the recipe base stores only grams/milliliters; pcs exist only as user inventory input and are converted using average product weights.

import { Unit } from './domain.types';

/** Average weight of one piece of a product, g; grows with the reference data. */
const AVERAGE_PIECE_WEIGHT_G: Record<string, number> = {
  'яйцо': 60,
  'лук': 150,
  'лук репчатый': 150,
  'помидор': 120,
  'огурец': 150,
  'картофель': 150,
  'морковь': 80,
  'перец': 150,
  'яблоко': 180,
  'банан': 120,
  'лимон': 100,
  'куриное филе': 200,
  'грудка куриная': 200,
};

/** Fallback weight for products whose "pieces" are not really pieces */
const FALLBACK_PIECE_WEIGHT_G = 100;

/** Converts a quantity to grams (volumes use density ≈ 1 g/ml). */
export function toGrams(name: string, quantity: number, unit: Unit): number {
  if (unit === 'g' || unit === 'ml') return quantity;
  const weight = AVERAGE_PIECE_WEIGHT_G[name.toLowerCase()] ?? FALLBACK_PIECE_WEIGHT_G;
  return quantity * weight;
}

/** Converts grams to the target unit for display (inverse of toGrams). */
export function fromGrams(name: string, grams: number, target: Unit): number {
  if (target === 'g' || target === 'ml') return Math.round(grams);
  const weight = AVERAGE_PIECE_WEIGHT_G[name.toLowerCase()] ?? FALLBACK_PIECE_WEIGHT_G;
  return Math.round((grams / weight) * 10) / 10;
}

/** Normalizes a product name: lowercase, collapsed whitespace; lemmatization planned for v1.1. */
export function normalizeIngredientName(raw: string): string {
  return raw.trim().toLowerCase().replace(/\s+/g, ' ');
}
