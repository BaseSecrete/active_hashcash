require "test_helper"

class ActiveHashcash::Reputation::UpdateAbuseScoreJobTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper

  def test_perform
    with_stubbed_job_fetch(ActiveHashcash::Reputation::UpdateAbuseScoreJob, "1.2.3.4\n203.0.113.0/24\n") do
      ActiveHashcash::Reputation::UpdateAbuseScoreJob.perform_now
    end
    assert_equal(100, ActiveHashcash::Reputation.scores("1.2.3.4")[:abuse])
    assert_equal(100, ActiveHashcash::Reputation.scores("203.0.113.50")[:abuse])
  end

  def test_perform_keeps_higher_score
    bodies = {
      "https://iplists.firehol.org/files/firehol_abusers_1d.netset" => "1.2.3.4\n",
      "https://iplists.firehol.org/files/abuseipdb_1d.ipset" => "",
      "https://netapi.com/api2/?method=compromised&dataset_type=ip&category=B,D" => "# NetAPI.com - compromised IPs, custom list.\n9.9.9.9\n",
      "https://iplists.firehol.org/files/firehol_abusers_30d.netset" => "1.2.3.4\n5.6.7.8\n9.9.9.9\n",
      "https://iplists.firehol.org/files/abuseipdb_30d.ipset" => "",
      "https://netapi.com/api2/?method=compromised&dataset_type=ip-all&window=30d&category=B,D" => "# NetAPI.com - compromised IPs, custom list.\n9.9.9.9\n8.8.4.4\n",
      nerd_url => nerd_csv,
    }
    with_stubbed_source_bodies(ActiveHashcash::Reputation::UpdateAbuseScoreJob::SOURCES, bodies) do
      ActiveHashcash::Reputation::UpdateAbuseScoreJob.perform_now
    end
    assert_equal(100, ActiveHashcash::Reputation.scores("1.2.3.4")[:abuse])
    assert_equal(50, ActiveHashcash::Reputation.scores("5.6.7.8")[:abuse])
    assert_equal(100, ActiveHashcash::Reputation.scores("9.9.9.9")[:abuse])
    assert_equal(50, ActiveHashcash::Reputation.scores("8.8.4.4")[:abuse])
  end

  def test_perform_imports_nerd_spam_as_abuse
    bodies = ActiveHashcash::Reputation::UpdateAbuseScoreJob::SOURCES.to_h { |source| [source.url, ""] }.merge(
      nerd_url => nerd_csv(
        "1.2.3.4,0,0,0,0,0.44,0,0,0,0,0",
        "5.6.7.8,0.9,0,0,0,0,0,0,0,0,0",
        "9.9.9.9,0,0,0,0,0,0,0,0,0,0"
      )
    )
    with_stubbed_source_bodies(ActiveHashcash::Reputation::UpdateAbuseScoreJob::SOURCES, bodies) do
      ActiveHashcash::Reputation::UpdateAbuseScoreJob.perform_now
    end
    assert_equal(44, ActiveHashcash::Reputation.scores("1.2.3.4")[:abuse])
    assert_equal(0, ActiveHashcash::Reputation.scores("5.6.7.8")[:abuse])
    assert_equal(0, ActiveHashcash::Reputation.scores("9.9.9.9")[:abuse])
  end

  private

  def nerd_url
    ActiveHashcash::Reputation::UpdateAbuseScoreJob::SOURCES.find { |source| source.is_a?(ActiveHashcash::Reputation::Source::Nerd) }.url
  end
end
