import unittest

from build_hosts import is_allowlisted, parse_line, valid_domain


class HostsParserTests(unittest.TestCase):
    def test_hosts_formats(self):
        self.assertEqual(parse_line("0.0.0.0 ads.example.com"), "ads.example.com")
        self.assertEqual(parse_line("127.0.0.1 tracker.example.com"), "tracker.example.com")
        self.assertEqual(parse_line("ads.example.com"), "ads.example.com")

    def test_adblock_rule(self):
        self.assertEqual(parse_line("||ads.example.com^"), "ads.example.com")
        self.assertEqual(parse_line("||ads.example.com^$third-party"), "ads.example.com")

    def test_rejects_bad_domains(self):
        for value in ("", "localhost", "bad..example.com", "-bad.example.com",
                      "bad-.example.com", "https://example.com/path",
                      "a" * 64 + ".example.com"):
            self.assertFalse(valid_domain(value), value)

    def test_comments_and_exceptions_ignored(self):
        self.assertIsNone(parse_line("# comment"))
        self.assertIsNone(parse_line("! comment"))
        self.assertIsNone(parse_line("@@||allowed.example.com^"))

    def test_only_connectivity_checks_are_default_allowlisted(self):
        self.assertTrue(is_allowlisted("connectivitycheck.gstatic.com"))
        self.assertTrue(is_allowlisted("x.connectivitycheck.gstatic.com"))
        self.assertFalse(is_allowlisted("imasdk.googleapis.com"))
        self.assertFalse(is_allowlisted("app-measurement.com"))
        self.assertFalse(is_allowlisted("ads.example.com"))


if __name__ == "__main__":
    unittest.main()
