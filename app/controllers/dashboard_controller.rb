class DashboardController < ApplicationController
  def index
    @products = Product.all
    @orders = Order.all
    @reviews = Review.all
    @vendors = Vendor.all
  end
end
