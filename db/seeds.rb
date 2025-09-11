# frozen_string_literal: true

require 'faker'

puts "Seeding database..."

# Wipe existing data
OrderItem.delete_all
Order.delete_all
Product.delete_all
User.delete_all

# === Users ===
users = Array.new(10) do
  User.create!(
    email: Faker::Internet.unique.email,
    name: Faker::Name.name,
    properties: { location: Faker::Address.city }
  )
end
puts "Created #{users.size} users."

# === Products ===
products = Array.new(20) do
  Product.create!(
    name: Faker::Commerce.product_name,
    sku: Faker::Alphanumeric.alphanumeric(number: 6).upcase,
    description: Faker::Lorem.sentence(word_count: 8),
    price: Faker::Commerce.price(range: 10.0..200.0),
    metadata: { category: Faker::Commerce.department }
  )
end
puts "Created #{products.size} products."

# === Orders + Items ===
orders = []
30.times do
  user = users.sample
  order = Order.create!(
    user: user,
    status: %w[pending placed shipped cancelled].sample,
    placed_at: Faker::Time.between(from: 30.days.ago, to: Time.now),
    metadata: {}
  )

  # add 1–4 products to each order
  products.sample(rand(1..4)).each do |product|
    quantity = rand(1..3)
    OrderItem.create!(
      order: order,
      product: product,
      quantity: quantity,
      unit_price: product.price,
      metadata: {}
    )
  end

  order.calculate_total
  order.save!
  orders << order
end
puts "Created #{orders.size} orders with items."

puts "✅ Seeding complete!"
