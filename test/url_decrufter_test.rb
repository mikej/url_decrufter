require 'minitest_helper'

class UrlDecrufterTest < Minitest::Test
  def test_that_it_has_a_version_number
    refute_nil ::UrlDecrufter::VERSION
  end

  def test_it_returns_cruft_free_url_unmodified
    assert_equal "http://www.google.co.uk/", UrlDecrufter::decruft("http://www.google.co.uk/")
  end

  def test_domain_checks_are_case_insensitive
    assert_equal "https://OPEN.SPOTIFY.COM/abc123", UrlDecrufter::decruft("https://OPEN.SPOTIFY.COM/abc123?si=xyz")
  end

  def test_it_returns_url_without_host_unmodified
    assert_equal "MyString", UrlDecrufter::decruft("MyString")
    assert_equal "/jobs/1?utm_source=feed", UrlDecrufter::decruft("/jobs/1?utm_source=feed")
  end

  def test_it_returns_unparseable_url_unmodified
    assert_equal "not a url", UrlDecrufter::decruft("not a url")
  end
end
