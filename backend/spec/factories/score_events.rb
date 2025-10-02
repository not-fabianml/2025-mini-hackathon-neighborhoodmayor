FactoryBot.define do
  factory :score_event do
    user { nil }
    neighborhood { nil }
    points { 1 }
    source { "MyString" }
    occurred_at { "2025-10-02 10:18:51" }
  end
end
