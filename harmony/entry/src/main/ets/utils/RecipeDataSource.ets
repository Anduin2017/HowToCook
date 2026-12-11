export class RecipeDataSource implements IDataSource {
  private ids: number[] = [];
  private listeners: DataChangeListener[] = [];

  constructor(ids: number[]) {
    this.ids = ids;
  }

  totalCount(): number {
    return this.ids.length;
  }

  getData(index: number): number {
    return this.ids[index];
  }

  registerDataChangeListener(listener: DataChangeListener): void {
    if (!this.listeners.includes(listener)) {
      this.listeners.push(listener);
    }
  }

  unregisterDataChangeListener(listener: DataChangeListener): void {
    this.listeners = this.listeners.filter((item: DataChangeListener) => item !== listener);
  }

  reset(ids: number[]): void {
    this.ids = ids;
    this.listeners.forEach((listener: DataChangeListener) => {
      listener.onDataReloaded();
    });
  }
}
