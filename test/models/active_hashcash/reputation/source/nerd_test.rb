require "test_helper"

class ActiveHashcash::Reputation::Source::NerdTest < ActiveSupport::TestCase
  def test_load_maps_spam_to_abuse_and_other_categories_to_attack
    source = ActiveHashcash::Reputation::Source::Nerd.new("https://example.test/nerd.csv")
    source.stub(:fetch, nerd_csv(
      "1.2.3.4,0.75,0.25,0,0,0.44,0,0,0,0,0",
      "5.6.7.8,0,0,0,0,0.9,0,0,0,0,0",
      "9.9.9.9,0,0,0,0,0,0,0,0,0,0"
    )) do
      source.load
    end

    assert_equal 2, source.entries.size

    scan = source.entries.find { |entry| entry.ip == IPAddr.new("1.2.3.4") }
    assert_equal 44, scan.abuse
    assert_equal 75, scan.attack

    spam = source.entries.find { |entry| entry.ip == IPAddr.new("5.6.7.8") }
    assert_equal 90, spam.abuse
    assert_equal 0, spam.attack
  end
end
