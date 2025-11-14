FactoryBot.define do
  factory :import do
    status { :pending }
    processed_rows { 0 }
    total_rows { 0 }

    after(:build) do |import|
      csv_content = "Full Name,Email\nTest User,test@example.com"
      import.file.attach(
        io: StringIO.new(csv_content),
        filename: 'test_import.csv',
        content_type: 'text/csv'
      )
    end

    trait :with_file do
      after(:build) do |import|
        csv_content = "Full Name,Email\nTest User,test@example.com"
        import.file.attach(
          io: StringIO.new(csv_content),
          filename: 'test_import.csv',
          content_type: 'text/csv'
        )
      end
    end

    trait :processing do
      status { :processing }
      processed_rows { 5 }
      total_rows { 10 }
    end

    trait :finished do
      status { :finished }
      processed_rows { 10 }
      total_rows { 10 }
    end

    trait :failed do
      status { :failed }
    end
  end
end

