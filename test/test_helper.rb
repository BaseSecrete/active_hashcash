# Configure Rails Environment
ENV["RAILS_ENV"] = "test"

require_relative "../test/dummy/config/environment"
ActiveRecord::Migrator.migrations_paths = [File.expand_path("../test/dummy/db/migrate", __dir__)]
ActiveRecord::Migrator.migrations_paths << File.expand_path("../db/migrate", __dir__)
require "rails/test_help"
require "minitest/mock"

# Load fixtures from the engine
if ActiveSupport::TestCase.respond_to?(:fixture_paths=)
  ActiveSupport::TestCase.fixture_paths = [File.expand_path("fixtures", __dir__)]
  ActionDispatch::IntegrationTest.fixture_paths = ActiveSupport::TestCase.fixture_paths
  ActiveSupport::TestCase.file_fixture_path = File.expand_path("fixtures", __dir__) + "/files"
  ActiveSupport::TestCase.fixtures :all
end

class ActiveSupport::TestCase
  def with_memory_cache
    previous_cache = Rails.cache
    Rails.cache = ActiveSupport::Cache::MemoryStore.new
    yield
  ensure
    Rails.cache = previous_cache
  end

  def with_stubbed_job_fetch(job_class, body)
    with_stubbed_source_bodies(job_class::SOURCES, Hash.new(body)) { yield }
  end

  def with_stubbed_source_bodies(sources, bodies)
    if sources.empty?
      yield
    else
      source, *rest = sources
      source.stub(:fetch, bodies[source.url]) do
        with_stubbed_source_bodies(rest, bodies) { yield }
      end
    end
  end

  def nerd_csv(*rows)
    header = "# ip,conf_scan,conf_login,conf_ddos,conf_ddos-amplifier,conf_spam,conf_malware_distribution,conf_cc,conf_botnet_drone,conf_phishing_site,conf_exploit\n"
    header + rows.map { |row| "#{row}\n" }.join
  end
end
