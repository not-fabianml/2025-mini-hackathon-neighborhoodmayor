FactoryBot.define do
  factory :mayor_title do
    neighborhood { nil }
    user { nil }
    week_start { "2025-10-02" }
    week_end { "2025-10-02" }
    score { 1 }
  end
end
