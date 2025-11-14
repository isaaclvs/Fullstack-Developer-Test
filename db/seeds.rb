# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

require 'faker'

# Clear existing data
puts "Clearing existing users..."
User.destroy_all

# Default admin user for easy testing
puts "Creating default admin user..."
admin = User.find_or_create_by!(email: 'admin@example.com') do |user|
  user.full_name = 'Admin User'
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = :admin
  user.avatar_image = 'https://i.pravatar.cc/150?img=1'
end
puts "✓ Created admin: #{admin.email} (password: password123)"

# Default regular user for testing
puts "Creating default regular user..."
regular_user = User.find_or_create_by!(email: 'user@example.com') do |user|
  user.full_name = 'Regular User'
  user.password = 'password123'
  user.password_confirmation = 'password123'
  user.role = :user
  user.avatar_image = 'https://i.pravatar.cc/150?img=2'
end
puts "✓ Created user: #{regular_user.email} (password: password123)"

# Create additional admin users
puts "Creating additional admin users..."
3.times do |i|
  admin_user = User.create!(
    full_name: Faker::Name.name,
    email: "admin#{i + 1}@example.com",
    password: 'password123',
    password_confirmation: 'password123',
    role: :admin,
    avatar_image: "https://i.pravatar.cc/150?img=#{i + 10}"
  )
  puts "✓ Created admin: #{admin_user.email}"
end

# Create additional regular users
puts "Creating additional regular users..."
10.times do |i|
  user = User.create!(
    full_name: Faker::Name.name,
    email: "user#{i + 1}@example.com",
    password: 'password123',
    password_confirmation: 'password123',
    role: :user,
    avatar_image: i < 5 ? "https://i.pravatar.cc/150?img=#{i + 20}" : nil
  )
  puts "✓ Created user: #{user.email}"
end

puts "\n#{'=' * 50}"
puts "Seeds completed successfully!"
puts "=" * 50
puts "\nDefault credentials:"
puts "  Admin: admin@example.com / password123"
puts "  User:  user@example.com / password123"
puts "\nTotal users created: #{User.count}"
puts "  - Admins: #{User.where(role: :admin).count}"
puts "  - Regular users: #{User.where(role: :user).count}"
puts "=" * 50
