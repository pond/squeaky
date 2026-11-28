require_relative 'lib/squeaky/version'

Gem::Specification.new do |s|
  s.name        = 'squeaky'
  s.version     = Squeaky::VERSION
  s.authors     = ['Andrew David Hodgkinson']
  s.email       = ['ahodgkin@rowing.org.uk']

  s.summary     = 'Sanitise, convert and syntax-highlight user-supplied markup (Textile, Markdown, AsciiDoc, HTML)'
  s.description = <<~DESCRIPTION
    An opinionated wrapper around HTML Pipeline. Converts Textile (RedCloth),
    AsciiDoc (Asciidoctor) and Markdown (Commonmarker, with Rouge fallback
    highlighting) to HTML, optionally auto-links bare URLs and adds a Selma
    sanitiser pass.
  DESCRIPTION
  s.homepage    = 'https://pond.org.uk/'
  s.license     = 'MIT'

  s.required_ruby_version = '>= 3.1'

  s.metadata['rubygems_mfa_required'] = 'true'

  s.files = Dir['lib/**/*.rb', 'README.md', 'CHANGELOG.md', 'LICENCE.txt']

  s.require_paths = ['lib']

  s.add_dependency 'html-pipeline',  '~> 3.2'
  s.add_dependency 'selma',          '>= 0.4'
  s.add_dependency 'rouge',          '~> 5.1'
  s.add_dependency 'actionview',     '>= 6.1'
  s.add_dependency 'rails_autolink', '~> 1.1'
  s.add_dependency 'RedCloth',       '~> 4.3'
  s.add_dependency 'commonmarker',   '~> 2.0'
  s.add_dependency 'asciidoctor',    '~> 2.0'

  s.add_development_dependency 'doggo',    '~> 1.4'
  s.add_development_dependency 'rake',     '~> 13.0'
  s.add_development_dependency 'railties', '>= 6.1'
  s.add_development_dependency 'rspec',    '~> 3.13'
end
