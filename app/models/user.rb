class User < ApplicationRecord
  has_many :orders, dependent: :nullify
  has_many :order_items, through: :orders
  has_many :purchased_products, -> { distinct }, through: :order_items, source: :product

  validates :email, presence: true, uniqueness: true

  # convenience: products user purchased with counts
  def purchased_products_with_counts
    Product
      .joins(:order_items)
      .where(order_items: { order_id: orders.select(:id) })
      .group('products.id')
      .select('products.*, SUM(order_items.quantity) as purchased_quantity')
  end
end
