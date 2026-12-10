# frozen_string_literal: true

require "ipaddr"
require "net/http"
require "uri"

module ActiveHashcash
  module Reputation
    class Source
      attr_reader :url, :entries

      def initialize(url, open_timeout: 5, read_timeout: 30, max_body_size: 100.megabytes)
        @url = url
        @open_timeout = open_timeout
        @read_timeout = read_timeout
        @max_body_size = max_body_size
        @entries = []
      end

      def load
        @entries = normalize(fetch)
        self
      end

      def fetch
        uri = URI(url)
        body = +""

        Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: @open_timeout, read_timeout: @read_timeout) do |http|
          http.request(Net::HTTP::Get.new(uri)) do |response|
            response.error! unless response.is_a?(Net::HTTPSuccess)
            response.read_body do |chunk|
              body << chunk
              raise "Response body exceeds #{@max_body_size} bytes" if body.bytesize > @max_body_size
            end
          end
        end

        body
      end

      def normalize(body)
        raise NotImplementedError
      end

      def parse_ip(string)
        ip = IPAddr.new(string)
        return if ip.private? || ip.loopback? || ip.link_local? || !ip.ipv4? || ip.prefix < IPv4Range::MIN_PREFIX
        ip
      rescue IPAddr::InvalidAddressError
        nil
      end

      class Entry
        attr_reader :ip, :abuse, :attack, :anonymous

        def initialize(ip, abuse: 0, attack: 0, anonymous: 0)
          @ip = ip
          @abuse = abuse
          @attack = attack
          @anonymous = anonymous
        end
      end

      class SimpleList < Source
        def initialize(url, abuse: 0, attack: 0, anonymous: 0, **options)
          super(url, **options)
          @abuse = abuse
          @attack = attack
          @anonymous = anonymous
        end

        def normalize(body)
          body.each_line.filter_map do |line|
            next if (line = line.strip).blank? || line.start_with?("#", ";")
            next unless (ip = parse_ip(line))
            Entry.new(ip, abuse: @abuse, attack: @attack, anonymous: @anonymous)
          end
        end
      end

      class Nerd < Source
        ABUSE_COLUMNS = %w[conf_spam].freeze
        ATTACK_COLUMNS = %w[conf_scan conf_login conf_ddos conf_ddos-amplifier conf_malware_distribution conf_cc conf_botnet_drone conf_phishing_site conf_exploit].freeze

        def normalize(body)
          abuse_indices = nil
          attack_indices = nil

          body.each_line.filter_map do |line|
            next if (line = line.strip).blank?
            if line.start_with?("#")
              next unless line.include?("conf_")
              names = line.delete_prefix("#").split(",").map(&:strip)
              abuse_indices = ABUSE_COLUMNS.map { |name| names.index(name) }
              attack_indices = ATTACK_COLUMNS.map { |name| names.index(name) }
              next
            end
            next unless abuse_indices && attack_indices

            values = line.split(",")
            abuse = abuse_indices.map { |i| (values[i].to_f * 100).round }.max
            attack = attack_indices.map { |i| (values[i].to_f * 100).round }.max
            next if abuse <= 0 && attack <= 0
            next unless (ip = parse_ip(values[0]))
            Entry.new(ip, abuse: abuse, attack: attack)
          end
        end
      end
    end
  end
end
