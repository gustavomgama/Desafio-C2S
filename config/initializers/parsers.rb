Dir[Rails.root.join("app/services/parsers/*.rb")].sort.each do |file|
  require file
end
