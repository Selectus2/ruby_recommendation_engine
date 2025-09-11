class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  validates :user, presence: true

  before_save :calculate_total

  enum :status, {
  pending: "pending",
  placed: "placed",
  shipped: "shipped",
  cancelled: "cancelled"
  }, prefix: true


  def calculate_total
    self.total_cents = order_items.to_a.sum do |oi|
      (oi.unit_price || 0) * (oi.quantity || 0)
    end
  end
end
