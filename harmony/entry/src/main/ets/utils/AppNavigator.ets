import { ArticleRouteParam, CategoryRouteParam, NavPathOptions, RecipeRouteParam, TimerRouteParam } from '../models/Models';

export class AppNavigator {
  static recipe(stack: NavPathStack, id: number): void {
    const param: RecipeRouteParam = { id: id };
    const options: NavPathOptions = { name: 'recipe', param: param };
    stack.pushPath(options);
  }

  static article(stack: NavPathStack, id: number): void {
    const param: ArticleRouteParam = { id: id };
    const options: NavPathOptions = { name: 'article', param: param };
    stack.pushPath(options);
  }

  static category(stack: NavPathStack, key: string, title: string): void {
    const param: CategoryRouteParam = { id: 0, key: key, title: title };
    const options: NavPathOptions = { name: 'category', param: param };
    stack.pushPath(options);
  }

  static timer(stack: NavPathStack, recipeId: number, minutes: number, label: string): void {
    const param: TimerRouteParam = { id: recipeId, minutes: minutes, label: label };
    const options: NavPathOptions = { name: 'timer', param: param };
    stack.pushPath(options);
  }
}
