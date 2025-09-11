# frozen_string_literal: true
require 'rumale'
require 'numo/narray'
require 'json'

namespace :recommendation do
  desc "Train product recommendation model"
  task train: :environment do
    data     = Recommendation::DataExtractor.user_product_matrix
    matrix   = data[:matrix].cast_to(Numo::DFloat) # Rumale needs float
    products = data[:products]

    # Example: KMeans clustering of products based on co-purchases
    kmeans = Rumale::Clustering::KMeans.new(n_clusters: 5, random_seed: 42)
    product_features = matrix.transpose # product vectors across users
    clusters = kmeans.fit_predict(product_features)

    puts "=== Product Clusters ==="
    cluster_map = Hash.new { |h, k| h[k] = [] }

    products.each_with_index do |product, idx|
      cluster_id = clusters[idx]
      puts "Product #{product.id} (#{product.name}) -> Cluster #{cluster_id}"
      cluster_map[cluster_id] << product.id
    end

    # Save model for later predictions
    File.open(Rails.root.join("tmp/recommendation_model.dump"), "wb") do |f|
      f.write(Marshal.dump(kmeans))
    end
    puts "[INFO] Saved trained model to tmp/recommendation_model.dump"

    # Save index map (product_id => feature_index)
    index_map = products.map.with_index { |p, i| [p.id, i] }.to_h
    File.write(Rails.root.join("tmp/product_index_map.json"), index_map.to_json)
    puts "[INFO] Saved product index map to tmp/product_index_map.json"

    # Save cluster map (cluster_id => product_ids)
    File.write(Rails.root.join("tmp/product_cluster_map.json"), cluster_map.to_json)
    puts "[INFO] Saved product cluster map to tmp/product_cluster_map.json"
  end
end
