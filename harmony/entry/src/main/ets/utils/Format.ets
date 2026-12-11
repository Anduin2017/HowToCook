import { CATEGORIES, RECIPES, ARTICLES } from '../data/GeneratedContent';
import { CategoryInfo, Recipe, TipArticle } from '../models/Models';

const RECIPE_MAP: Map<number, Recipe> = new Map<number, Recipe>(
  RECIPES.map((item: Recipe): [number, Recipe] => [item.id, item])
);
const ARTICLE_MAP: Map<number, TipArticle> = new Map<number, TipArticle>(
  ARTICLES.map((item: TipArticle): [number, TipArticle] => [item.id, item])
);

export class Format {
  static category(key: string): CategoryInfo {
    const found = CATEGORIES.find((item: CategoryInfo) => item.key === key);
    if (found !== undefined) {
      return found;
    }
    return {
      key: key,
      name: '家常',
      english: 'HOME',
      mark: '食',
      color: '#8A7962',
      description: '家常味道'
    };
  }

  static recipe(id: number): Recipe {
    return RECIPE_MAP.get(id) ?? RECIPES[0];
  }

  static article(id: number): TipArticle {
    return ARTICLE_MAP.get(id) ?? ARTICLES[0];
  }

  static recipeIdsByCategory(category: string): number[] {
    return RECIPES.filter((item: Recipe) => category === 'all' || item.category === category)
      .map((item: Recipe) => item.id);
  }

  static difficulty(value: number): string {
    return '★'.repeat(Math.max(1, value)) + '☆'.repeat(Math.max(0, 5 - value));
  }

  static sourceUrl(path: string): string {
    const segments = path.split('/').map((part: string) => encodeURIComponent(part));
    return `https://github.com/Anduin2017/HowToCook/blob/master/${segments.join('/')}`;
  }

  static extractMinutes(text: string): number[] {
    const result: number[] = [];
    const regex = /(\d+(?:\.\d+)?)\s*(分钟|小时)/g;
    let match = regex.exec(text);
    while (match !== null) {
      const value = Number(match[1]);
      const minutes = match[2] === '小时' ? value * 60 : value;
      if (minutes >= 1 && minutes <= 240 && !result.includes(minutes)) {
        result.push(minutes);
      }
      match = regex.exec(text);
    }
    return result.slice(0, 3);
  }
}
