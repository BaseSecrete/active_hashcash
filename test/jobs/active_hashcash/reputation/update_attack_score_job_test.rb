require "test_helper"

class ActiveHashcash::Reputation::UpdateAttackScoreJobTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  def test_perform
    with_stubbed_job_fetch(ActiveHashcash::Reputation::UpdateAttackScoreJob, "1.2.3.4\n203.0.113.0/24\n") do
      ActiveHashcash::Reputation::UpdateAttackScoreJob.perform_now
    end
    assert_equal(100, ActiveHashcash::Reputation.scores("1.2.3.4")[:attack])
    assert_equal(100, ActiveHashcash::Reputation.scores("203.0.113.50")[:attack])
  end

  def test_perform_keeps_higher_score
    bodies = {
      "https://iplists.firehol.org/files/firehol_level1.netset" => "1.2.3.4\n",
      "https://iplists.firehol.org/files/firehol_level2.netset" => "",
      "https://iplists.firehol.org/files/firehol_level3.netset" => "5.6.7.8\n",
      "https://netapi.com/api2/?method=compromised&dataset_type=ip&category=C" => "# NetAPI.com - compromised IPs, custom list.\n8.8.4.4\n",
      "https://iplists.firehol.org/files/firehol_level4.netset" => "1.2.3.4\n9.9.9.9\n",
      "https://netapi.com/api2/?method=compromised&dataset_type=ip-all&window=30d&category=C" => "# NetAPI.com - compromised IPs, custom list.\n8.8.4.4\n4.4.4.4\n",
      nerd_url => nerd_csv,
    }
    with_stubbed_source_bodies(ActiveHashcash::Reputation::UpdateAttackScoreJob::SOURCES, bodies) do
      ActiveHashcash::Reputation::UpdateAttackScoreJob.perform_now
    end
    assert_equal(100, ActiveHashcash::Reputation.scores("1.2.3.4")[:attack])
    assert_equal(50, ActiveHashcash::Reputation.scores("5.6.7.8")[:attack])
    assert_equal(25, ActiveHashcash::Reputation.scores("9.9.9.9")[:attack])
    assert_equal(100, ActiveHashcash::Reputation.scores("8.8.4.4")[:attack])
    assert_equal(50, ActiveHashcash::Reputation.scores("4.4.4.4")[:attack])
  end

  def test_perform_imports_nerd_categories_as_attack
    bodies = ActiveHashcash::Reputation::UpdateAttackScoreJob::SOURCES.to_h { |source| [source.url, ""] }.merge(
      nerd_url => nerd_csv(
        "1.2.3.4,0.75,0.25,0,0,0.44,0,0,0,0,0",
        "5.6.7.8,0,0,0,0,0.9,0,0,0,0,0",
        "9.9.9.9,0,0,0,0,0,0,0,0,0,0"
      )
    )
    with_stubbed_source_bodies(ActiveHashcash::Reputation::UpdateAttackScoreJob::SOURCES, bodies) do
      ActiveHashcash::Reputation::UpdateAttackScoreJob.perform_now
    end
    assert_equal(75, ActiveHashcash::Reputation.scores("1.2.3.4")[:attack])
    assert_equal(0, ActiveHashcash::Reputation.scores("5.6.7.8")[:attack])
    assert_equal(0, ActiveHashcash::Reputation.scores("9.9.9.9")[:attack])
  end

  private

  def nerd_url
    ActiveHashcash::Reputation::UpdateAttackScoreJob::SOURCES.find { |source| source.is_a?(ActiveHashcash::Reputation::Source::Nerd) }.url
  end
end
