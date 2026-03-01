class Product < ApplicationRecord
  belongs_to :vendor
  belongs_to :category
  has_many :reviews
  has_many :order_items
end
