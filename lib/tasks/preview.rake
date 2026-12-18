if Rails.env.development?
  namespace :preview do
    desc "Create the local Folio preview administrator"
    task staff: :environment do
      require "io/console"
      console = IO.console or abort "Run this task in an interactive terminal."
      email = "mara@example.test"
      abort "The preview account already exists." if User.exists?(email: email)

      password = console.getpass("Choose a local preview password (12–72 characters): ")
      abort "Passwords differ." unless password == console.getpass("Confirm password: ")

      User.transaction do
        Rails.application.load_seed
        user = User.create!(name: "Mara Klein", email: email, password: password)
        %w[handsomecake-goodies spacy-noodles].each do |slug|
          user.brand_memberships.create!(brand: Brand.find_by!(slug: slug), role: :admin)
        end
      end
      puts "Sign in as #{email} with the password you just chose."
    end
  end
end
