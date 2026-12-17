require "url_decrufter/version"

require "uri"

module UrlDecrufter
  class UrlFilter
    attr_accessor :uri

    def initialize(uri)
      @uri = uri.dup
    end

    def params
      return [] if @uri.query.nil?
      @uri.query.split("&").map { |p| p.split("=") }
    end

    def filtered_params
      params
    end

    def update_params(new_params)
      # may end up with 0 query params after filtering, in which case set query to
      # nil to avoid trailing '?' on the URL
      if new_params.size > 0
        @uri.query = new_params.map { |name, value | "#{name}=#{value}" }.join("&")
      else
        @uri.query = nil
      end
    end

    def filter
      update_params(filtered_params) if filter_applies?

      uri
    end

    def filter_applies?
      true
    end

    def domain
      @uri.host.downcase
    end

    def domain_or_subdomain_of?(to_match)
      domain == to_match || domain.end_with?(".#{to_match}")
    end
  end

  class GoogleAnalytics < UrlFilter
    def filtered_params
      params.reject do |name, value|
        name.start_with? "utm_"
      end
    end
  end

  class GUCE < UrlFilter
    def filtered_params
      params.reject do |name, value|
        name.start_with?("guce_") || name == "guccounter"
      end
    end
  end

  class TwitterTracking < UrlFilter
    def filtered_params
      params.reject do |name, _|
        name == "twclid"
      end
    end
  end

  # Filter to strip the `cmdf` query param used by The Magic Highlighter (Safari extension)
  class MagicHighlighter < UrlFilter
    def filtered_params
      params.reject do |name, value|
        name == "cmdf"
      end
    end
  end

  class OpenSubstack < UrlFilter
    def filtered_params
      params.reject do |name, value|
        name == "r"
      end
    end

    def filter_applies?
      domain == "open.substack.com"
    end
  end

  class LinkedIn < UrlFilter
    def filtered_params
      params.reject do |name, value|
        %[trackingId refId midToken midSig trkEmail eid otpToken].include? name
      end
    end

    def filter_applies?
      domain == "www.linkedin.com"
    end
  end

  class Wikipedia < UrlFilter
    def filtered_params
      params.reject do |name, _|
        name == "wprov"
      end
    end

    def filter_applies?
      domain_or_subdomain_of? "wikipedia.org"
    end
  end

  class Spotify < UrlFilter
    def filtered_params
      params.reject do |name, _|
        name == "si"
      end
    end

    def filter_applies?
      domain == "open.spotify.com"
    end
  end

  FILTERS = [GoogleAnalytics, GUCE, TwitterTracking, MagicHighlighter, OpenSubstack,
             LinkedIn, Wikipedia, Spotify]

  # Returns url unchanged if it isn't a web address with a host, e.g. "MyString" or
  # "not a url", since the filters need a host to decide whether they apply.
  def self.decruft(url)
    uri = URI(url)
    return url if uri.host.nil?

    result = FILTERS.reduce(uri) { |uri, filter_class| filter_class.new(uri).filter }

    url.is_a?(String) ? result.to_s : result
  rescue URI::InvalidURIError
    url
  end
end
