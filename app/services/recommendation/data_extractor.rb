# frozen_string_literal: true

require 'numo/narray'

module Recommendation
  class DataExtractor
    # Build a user x product purchase matrix (binary or counts)
    def self.user_product_matrix
      users = User.order(:id).to_a
      products = Product.order(:id).to_a

      matrix = Numo::Int32.zeros(users.size, products.size)

      users.each_with_index do |user, u_idx|
        user.orders.includes(:order_items).each do |order|
          order.order_items.each do |item|
            p_idx = products.index(item.product)
            matrix[u_idx, p_idx] += item.quantity if p_idx
          end
        end
      end

      { matrix:, users:, products: }
    end

    # Build a product-product co-occurrence matrix
    def self.product_cooccurrence_matrix
      _, users, products = user_product_matrix.values_at(:matrix, :users, :products)

      co_matrix = Numo::Int32.zeros(products.size, products.size)

      users.each do |user|
        product_ids = user.purchased_products.pluck(:id)
        product_ids.combination(2).each do |a, b|
          i = products.index { |p| p.id == a }
          j = products.index { |p| p.id == b }
          next unless i && j
          co_matrix[i, j] += 1
          co_matrix[j, i] += 1
        end
      end

      { co_matrix:, products: }
    end
  end
end
