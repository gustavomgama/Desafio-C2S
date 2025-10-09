source "https://rubygems.org"

gem "rails", "~> 8.0.3"
gem "propshaft"
gem "pg", "~> 1.1"
gem "puma", ">= 5.0"
gem "importmap-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "cssbundling-rails"
gem "jbuilder"
gem "tzinfo-data", platforms: %i[ windows jruby ]
gem "bootsnap", require: false
gem "kamal", require: false
gem "thruster", require: false
gem "sidekiq"
gem "redis"
gem "mail"
# gem "bcrypt", "~> 3.1.7"
# gem "image_processing", "~> 1.2"

group :development do
  gem "web-console"
end

group :development, :test do
  gem "debug", platforms: %i[ mri windows ], require: "debug/prelude"
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false
  gem "rspec-rails", "> 8"
end

group :test do
  gem "simplecov", require: false
  gem "factory_bot_rails"
  gem "faker"
  gem "shoulda-matchers"
end
