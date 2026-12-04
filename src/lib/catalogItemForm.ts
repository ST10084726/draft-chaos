import { priceTagFor } from './pricing';

export type CatalogItemFormValues = {
  name: string;
  categoryId: string;
  categorySlug: string;
  sourceFranchise: string;
  description: string;
  price: number;
  imageUrl: string;
  imageAttribution: string;
  imageSourceUrl: string;
  isActive: boolean;
  approveImage: boolean;
};

export function defaultCatalogItemForm(partial?: Partial<CatalogItemFormValues>): CatalogItemFormValues {
  return {
    name: '',
    categoryId: '',
    categorySlug: '',
    sourceFranchise: '',
    description: '',
    price: 5,
    imageUrl: '',
    imageAttribution: '',
    imageSourceUrl: '',
    isActive: false,
    approveImage: false,
    ...partial,
  };
}

export function validateCatalogItemForm(
  values: CatalogItemFormValues,
  mode: 'create' | 'edit',
): string[] {
  const errors: string[] = [];
  const name = values.name.trim();
  if (!name) errors.push('Item name is required.');
  if (!values.categoryId) errors.push('Category is required.');
  const price = values.price;
  if (!Number.isInteger(price) || price < 1 || price > 10) {
    errors.push('Base price must be an integer from $1 to $10.');
  }
  if (values.approveImage && !values.imageUrl.trim()) {
    errors.push('Approve image requires a validated image URL or upload.');
  }
  if (values.isActive && !values.approveImage && !values.imageUrl.trim() && mode === 'create') {
    errors.push('Active items need an approved image — save as inactive draft or approve an image.');
  }
  return errors;
}

export function memeTagForPrice(price: number): string {
  return priceTagFor(price);
}