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
    job = ActiveHashcash::Reputation::UpdateAbuseScoreJob.new
    bodies = {
      "https://iplists.firehol.org/files/firehol_abusers_1d.netset" => "1.2.3.4\n",
      "https://iplists.firehol.org/files/abuseipdb_1d.ipset" => "",
      "https://netapi.com/api2/?method=compromised&dataset_type=ip&category=B,D" => "# NetAPI.com - compromised IPs, custom list.\n9.9.9.9\n",
      "https://iplists.firehol.org/files/firehol_abusers_30d.netset" => "1.2.3.4\n5.6.7.8\n9.9.9.9\n",
      "https://iplists.firehol.org/files/abuseipdb_30d.ipset" => "",
      "https://netapi.com/api2/?method=compromised&dataset_type=ip-all&window=30d&category=B,D" => "# NetAPI.com - compromised IPs, custom list.\n9.9.9.9\n8.8.4.4\n",
      ActiveHashcash::Reputation::UpdateScoreJob::NERD_URL => nerd_csv,
    }
    job.define_singleton_method(:fetch) { |url = nil| bodies.fetch(url) }
    ActiveHashcash::Reputation::UpdateAbuseScoreJob.stub(:new, job) do
      ActiveHashcash::Reputation::UpdateAbuseScoreJob.perform_now
    end
    assert_equal(100, ActiveHashcash::Reputation.scores("1.2.3.4")[:abuse])
    assert_equal(50, ActiveHashcash::Reputation.scores("5.6.7.8")[:abuse])
    assert_equal(100, ActiveHashcash::Reputation.scores("9.9.9.9")[:abuse])
    assert_equal(50, ActiveHashcash::Reputation.scores("8.8.4.4")[:abuse])
  end

  def test_perform_imports_nerd_spam_as_abuse
    job = ActiveHashcash::Reputation::UpdateAbuseScoreJob.new
    bodies = ActiveHashcash::Reputation::UpdateAbuseScoreJob::URLS.keys.index_with { "" }.merge(
      ActiveHashcash::Reputation::UpdateScoreJob::NERD_URL => nerd_csv(
        "1.2.3.4,0,0,0,0,0.44,0,0,0,0,0",
        "5.6.7.8,0.9,0,0,0,0,0,0,0,0,0",
        "9.9.9.9,0,0,0,0,0,0,0,0,0,0"
      )
    )
    job.define_singleton_method(:fetch) { |url = nil| bodies.fetch(url) }
    ActiveHashcash::Reputation::UpdateAbuseScoreJob.stub(:new, job) do
      ActiveHashcash::Reputation::UpdateAbuseScoreJob.perform_now
    end
    assert_equal(44, ActiveHashcash::Reputation.scores("1.2.3.4")[:abuse])
    assert_equal(0, ActiveHashcash::Reputation.scores("5.6.7.8")[:abuse])
    assert_equal(0, ActiveHashcash::Reputation.scores("9.9.9.9")[:abuse])
  end

  private

  def nerd_csv(*rows)
    header = "# ip,conf_scan,conf_login,conf_ddos,conf_ddos-amplifier,conf_spam,conf_malware_distribution,conf_cc,conf_botnet_drone,conf_phishing_site,conf_exploit\n"
    header + rows.map { |row| "#{row}\n" }.join
  end
end
