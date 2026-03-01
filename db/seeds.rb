NUM_OF_RECORDS_TO_CREATE = 1_000_000
BATCH_SIZE = 5_000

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

now = Time.current

# Vendors
num_vendors = [NUM_OF_RECORDS_TO_CREATE / 2, 5].max
vendor_rows = num_vendors.times.map do |i|
  name = VENDOR_NAMES[i % VENDOR_NAMES.size]
  name = "#{name} #{i / VENDOR_NAMES.size + 1}" if i >= VENDOR_NAMES.size
  { name: name, contact_email: "#{name.parameterize}@example.com",
    created_at: now, updated_at: now }
end
vendor_rows.each_slice(BATCH_SIZE) { |batch| Vendor.insert_all(batch) }
vendor_ids = Vendor.pluck(:id)
puts "Created #{vendor_ids.size} vendors"

# Categories
cat_rows = CATEGORY_NAMES.map do |name|
  { name: name, description: "All things related to #{name.downcase}.",
    created_at: now, updated_at: now }
end
Category.insert_all(cat_rows)
category_ids = Category.pluck(:id)
puts "Created #{category_ids.size} categories"

# Products
NUM_OF_RECORDS_TO_CREATE.times.each_slice(BATCH_SIZE) do |batch|
  rows = batch.map do |i|
    { name: "#{ADJECTIVES.sample} #{MATERIALS.sample} #{NOUNS.sample}",
      price: rand(9.99..299.99).round(2),
      sku: "SKU-#{format('%06d', i + 1)}",
      vendor_id: vendor_ids.sample,
      category_id: category_ids.sample,
      created_at: now, updated_at: now }
  end
  Product.insert_all(rows)
end
product_ids = Product.pluck(:id)
product_prices = Product.pluck(:id, :price).to_h
puts "Created #{product_ids.size} products"

# Customers
num_customers = [NUM_OF_RECORDS_TO_CREATE, 20].max
num_customers.times.each_slice(BATCH_SIZE) do |batch|
  rows = batch.map do |i|
    first = FIRST_NAMES.sample
    last = LAST_NAMES.sample
    { name: "#{first} #{last}",
      email: "#{first.downcase}.#{last.downcase}.#{i}@example.com",
      created_at: now, updated_at: now }
  end
  Customer.insert_all(rows)
end
customer_ids = Customer.pluck(:id)
puts "Created #{customer_ids.size} customers"

# Orders + OrderItems
NUM_OF_RECORDS_TO_CREATE.times.each_slice(BATCH_SIZE) do |batch|
  order_rows = batch.map do
    { customer_id: customer_ids.sample, status: ORDER_STATUSES.sample,
      total: 0, created_at: now, updated_at: now }
  end
  order_ids = Order.insert_all(order_rows).map { |r| r["id"] }

  item_rows = []
  order_totals = {}
  order_ids.each do |order_id|
    total = 0.0
    rand(1..5).times do
      product_id = product_ids.sample
      quantity = rand(1..4)
      unit_price = product_prices[product_id]
      item_rows << { order_id: order_id, product_id: product_id,
                     quantity: quantity, unit_price: unit_price,
                     created_at: now, updated_at: now }
      total += quantity * unit_price
    end
    order_totals[order_id] = total.round(2)
  end
  item_rows.each_slice(BATCH_SIZE) { |items| OrderItem.insert_all(items) }

  order_totals.each_slice(BATCH_SIZE) do |slice|
    cases = slice.map { |id, t| "WHEN #{id} THEN #{t}" }.join(" ")
    ids = slice.map(&:first).join(",")
    Order.connection.execute(
      "UPDATE orders SET total = CASE id #{cases} END WHERE id IN (#{ids})"
    )
  end
end
puts "Created #{Order.count} orders with line items"

# Reviews
(NUM_OF_RECORDS_TO_CREATE * 2).times.each_slice(BATCH_SIZE) do |batch|
  rows = batch.map do
    { product_id: product_ids.sample, customer_id: customer_ids.sample,
      rating: rand(1..5), body: REVIEW_BODIES.sample,
      created_at: now, updated_at: now }
  end
  Review.insert_all(rows)
end
puts "Created #{Review.count} reviews"

puts "=" * 50
puts "Done! Seeding complete."
