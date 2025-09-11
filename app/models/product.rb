class Product < ApplicationRecord
  has_many :order_items, dependent: :restrict_with_error
  has_many :orders, through: :order_items

  validates :name, :sku, :price, presence: true
  validates :sku, uniqueness: true

  # scope for active / by category examples
  scope :by_sku, ->(sku) { where(sku: sku) }
end
