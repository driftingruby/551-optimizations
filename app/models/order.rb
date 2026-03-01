class Order < ApplicationRecord
  belongs_to :customer
  has_many :order_items

  def status_color
    case status
    when "completed"
      "bg-green-100 text-green-800"
    when "pending"
      "bg-yellow-100 text-yellow-800"
    when "shipped"
      "bg-blue-100 text-blue-800"
    when "cancelled"
      "bg-red-100 text-red-800"
    else
      "bg-gray-100 text-gray-800"
    end
  end
end
