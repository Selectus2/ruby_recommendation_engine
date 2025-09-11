# frozen_string_literal: true
require 'json'
require 'set'

module Recommendation
  class Engine
    CLUSTER_PATH = Rails.root.join('tmp/product_cluster_map.json')

    def initialize
      @cluster_map = if File.exist?(CLUSTER_PATH)
                       JSON.parse(File.read(CLUSTER_PATH))
                     else
                       {}
                     end
    end

    # Main entrypoint: recommend products for a given user
    def recommend_for_user(user, limit: 3)
      # Get products the user has already purchased
      purchased_ids = user.orders.joins(:order_items).pluck("order_items.product_id").uniq
      
      # If user has no purchases, return random products
      if purchased_ids.empty?
        return Product.limit(limit).order("RANDOM()")
      end

      # Find clusters of purchased products
      purchased_clusters = Set.new
      purchased_ids.each do |product_id|
        @cluster_map.each do |cluster_id, product_ids|
          if product_ids.include?(product_id)
            purchased_clusters << cluster_id
          end
        end
      end

      # Get all products from those clusters
      recommended_product_ids = Set.new
      purchased_clusters.each do |cluster_id|
        cluster_products = @cluster_map[cluster_id] || []
        recommended_product_ids.merge(cluster_products)
      end

      # Remove already purchased products
      recommended_product_ids -= purchased_ids

      # Return random sample from recommended products
      Product.where(id: recommended_product_ids.to_a).sample(limit)
    end

    private
  end
end
