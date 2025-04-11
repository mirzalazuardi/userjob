# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
30.times do |x|
  user = User.create!(name: Faker::TvShows::Simpsons.character,
              email: "user#{x}@mail.com",
              phone: Faker::PhoneNumber.phone_number)
  random_num = rand(2) + 1

  random_num.times do |y|
    Job.create!(title: Faker::Job.title,
                description: Faker::Lorem.sentence,
                status: Job::STATUSES.sample,
                user_id: user.id
        )
  end
end
