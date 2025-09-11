class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :order, :product, :quantity, :unit_price, presence: true
  validates :quantity, numericality: { greater_than: 0 }

  # convenience: total price for this line
  def total_price
    unit_price * quantity
  end
end
