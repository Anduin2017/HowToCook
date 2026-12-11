export interface RecipeImage {
  src: string;
  thumb: string;
  caption: string;
}

export interface LinkInfo {
  label: string;
  target: string;
  recipeId: number;
  articleId: number;
}

export interface ContentBlock {
  id: string;
  kind: string;
  text: string;
  level: number;
  number: number;
  images: RecipeImage[];
  links: LinkInfo[];
  rows: string[][];
}

export interface CategoryInfo {
  key: string;
  name: string;
  english: string;
  mark: string;
  color: string;
  description: string;
}

export interface Recipe {
  id: number;
  name: string;
  title: string;
  category: string;
  summary: string;
  difficulty: number;
  calories: number;
  duration: string;
  minutes: number;
  servings: string;
  cover: string;
  coverFull: string;
  gallery: RecipeImage[];
  ingredients: string[];
  calculation: ContentBlock[];
  blocks: ContentBlock[];
  notes: ContentBlock[];
  sourcePath: string;
  featured: boolean;
  search: string;
}

export interface TipArticle {
  id: number;
  title: string;
  category: string;
  mark: string;
  summary: string;
  cover: string;
  blocks: ContentBlock[];
  sourcePath: string;
  search: string;
}

export interface RouteParam {
  id: number;
}

export interface RecipeRouteParam extends RouteParam {
}

export interface CategoryRouteParam {
  id: number;
  key: string;
  title: string;
}

export interface ArticleRouteParam extends RouteParam {
}

export interface TimerRouteParam extends RouteParam {
  minutes: number;
  label: string;
}

export interface NavPathOptions {
  name: string;
  param: RouteParam | CategoryRouteParam | TimerRouteParam;
}

export interface AnimationOptions {
  duration: number;
  curve?: Curve;
  delay?: number;
}

export interface TimerVibrationOptions {
  type: string;
  duration: number;
}

export interface VibrationAttribute {
  id: number;
  usage: string;
}
