require "test_helper"

class ActiveHashcash::Reputation::Source::SimpleListTest < ActiveSupport::TestCase
  def test_load_assigns_score_to_the_given_attribute
    source = ActiveHashcash::Reputation::Source::SimpleList.new("https://example.test/list", attack: 75)
    source.stub(:fetch, "1.2.3.4\n# comment\n203.0.113.0/24\n") do
      source.load
    end

    assert_equal 2, source.entries.size
    assert_equal IPAddr.new("1.2.3.4"), source.entries.first.ip
    assert_equal 0, source.entries.first.abuse
    assert_equal 75, source.entries.first.attack
    assert_equal 0, source.entries.first.anonymous
    assert_equal IPAddr.new("203.0.113.0/24"), source.entries.last.ip
  end

  def test_load_skips_invalid_and_private_addresses
    source = ActiveHashcash::Reputation::Source::SimpleList.new("https://example.test/list", abuse: 100)
    source.stub(:fetch, "10.0.0.1\nnot-an-ip\n8.8.8.8\n") do
      source.load
    end

    assert_equal [IPAddr.new("8.8.8.8")], source.entries.map(&:ip)
  end
end
