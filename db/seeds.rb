NUM_OF_RECORDS_TO_CREATE = 1000

puts "Seeding with NUM_OF_RECORDS_TO_CREATE = #{NUM_OF_RECORDS_TO_CREATE}"
puts "=" * 50

FIRST_NAMES = %w[Alice Bob Charlie Diana Eve Frank Grace Hank Ivy Jack Kate Leo Mia Noah Olivia Paul Quinn Rosa Sam Tina]
LAST_NAMES = %w[Smith Johnson Williams Brown Jones Garcia Miller Davis Rodriguez Martinez Anderson Taylor Thomas Hernandez Moore]

ADJECTIVES = %w[Premium Deluxe Ultra Classic Essential Pro Elite Basic Super Mega Eco Smart Slim Turbo Flex]
NOUNS = %w[Widget Gadget Gizmo Doohickey Thingamajig Contraption Device Tool Instrument Apparatus Module Unit]
MATERIALS = %w[Steel Titanium Carbon Bamboo Copper Aluminum Ceramic Graphite Silicon Polymer]

VENDOR_NAMES = [
  "Acme Corp", "Globex Industries", "Initech", "Umbrella Co", "Stark Supplies",
  "Wayne Enterprises", "Wonka Industries", "Cyberdyne Systems", "Soylent Corp", "Tyrell Corp",
  "Weyland-Yutani", "Oscorp", "LexCorp", "Massive Dynamic", "Aperture Science",
  "Black Mesa", "Dharma Initiative", "Hanso Foundation", "Vault-Tec", "Abstergo Industries"
]

CATEGORY_NAMES = [
  "Electronics", "Home & Garden", "Sports & Outdoors", "Automotive",
  "Health & Beauty", "Toys & Games", "Office Supplies", "Industrial",
  "Food & Beverage", "Clothing & Accessories"
]

REVIEW_BODIES = [
  "Works great, exactly what I needed!",
  "Decent quality for the price.",
  "Not what I expected, but it works.",
  "Absolutely love this product!",
  "Broke after a week. Very disappointed.",
  "Solid build quality. Would buy again.",
  "Meh, it's okay I guess.",
  "Best purchase I've made this year!",
  "Arrived damaged but replacement was perfect.",
  "Good value, nothing fancy but gets the job done.",
  "Exceeded my expectations in every way.",
  "The instructions were terrible but the product is fine.",
  "Would recommend to a friend.",
  "Overpriced for what you get.",
  "Five stars, no complaints whatsoever!"
]

ORDER_STATUSES = %w[pending completed shipped cancelled]

puts "Clearing existing data..."
OrderItem.delete_all
Review.delete_all
Order.delete_all
Product.delete_all
Customer.delete_all
Category.delete_all
Vendor.delete_all

num_vendors = [ NUM_OF_RECORDS_TO_CREATE / 2, 5 ].max
vendors = num_vendors.times.map do |i|
  name = VENDOR_NAMES[i % VENDOR_NAMES.size]
  name = "#{name} #{i / VENDOR_NAMES.size + 1}" if i >= VENDOR_NAMES.size
  Vendor.create!(
    name: name,
    contact_email: "#{name.parameterize}@example.com"
  )
end
puts "Created #{vendors.size} vendors"

categories = CATEGORY_NAMES.map do |name|
  Category.create!(name: name, description: "All things related to #{name.downcase}.")
end
puts "Created #{categories.size} categories"

products = NUM_OF_RECORDS_TO_CREATE.times.map do |i|
  Product.create!(
    name: "#{ADJECTIVES.sample} #{MATERIALS.sample} #{NOUNS.sample}",
    price: (rand(9.99..299.99)).round(2),
    sku: "SKU-#{format('%06d', i + 1)}",
    vendor: vendors.sample,
    category: categories.sample
  )
end
puts "Created #{products.size} products"

num_customers = [ NUM_OF_RECORDS_TO_CREATE, 20 ].max
customers = num_customers.times.map do |i|
  first = FIRST_NAMES.sample
  last = LAST_NAMES.sample
  Customer.create!(
    name: "#{first} #{last}",
    email: "#{first.downcase}.#{last.downcase}.#{i}@example.com"
  )
end
puts "Created #{customers.size} customers"

num_orders = NUM_OF_RECORDS_TO_CREATE
orders = num_orders.times.map do
  order = Order.create!(
    customer: customers.sample,
    status: ORDER_STATUSES.sample,
    total: 0
  )

  num_items = rand(1..5)
  total = 0
  num_items.times do
    product = products.sample
    quantity = rand(1..4)
    unit_price = product.price
    OrderItem.create!(
      order: order,
      product: product,
      quantity: quantity,
      unit_price: unit_price
    )
    total += quantity * unit_price
  end

  order.update!(total: total.round(2))
  order
end
puts "Created #{orders.size} orders with line items"

num_reviews = NUM_OF_RECORDS_TO_CREATE * 2
num_reviews.times do
  Review.create!(
    product: products.sample,
    customer: customers.sample,
    rating: rand(1..5),
    body: REVIEW_BODIES.sample
  )
end
puts "Created #{num_reviews} reviews"

puts "=" * 50
puts "Done! Seeding complete."
