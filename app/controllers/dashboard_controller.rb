class DashboardController < ApplicationController
  def index
    @pagy_products, @products = pagy(:offset, Product.includes(:vendor, :category, :reviews))
    @pagy_orders, @orders = pagy(:offset, Order.includes(:customer, order_items: :product))
    @pagy_reviews, @reviews = pagy(:offset, Review.includes(:customer, :product))
    @pagy_vendors, @vendors = pagy(:offset, Vendor.includes(products: :order_items))
  end
end
