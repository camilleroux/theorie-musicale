module ApplicationHelper
  AUTHOR_ID = 'https://www.camilleroux.com/#person'
  UMAMI_WEBSITE_ID = '744d9792-6815-44c5-8680-b998c4ded841' # stats.camilleroux.com
  AUTHOR_PHOTO_URL = 'https://www.camilleroux.com/content/images/size/w256h256/format/jpeg/2025/05/camillecouleur---lowres-2.jpg'

  # Logo: an eighth note on a staff, drawn in currentColor
  def brand_mark_svg
    tag.svg(viewBox: '0 0 24 24', width: 24, height: 24, fill: 'none', 'aria-hidden': true) do
      safe_join([
        tag.path(d: 'M2 7h20M2 11h20M2 15h20M2 19h20', stroke: 'currentColor', 'stroke-width': 1, opacity: 0.35),
        tag.ellipse(cx: 9.5, cy: 18, rx: 3.2, ry: 2.4, transform: 'rotate(-20 9.5 18)', fill: 'currentColor'),
        tag.path(d: 'M12.4 17.2V3.5c2.2 1.6 5.6 2.4 5.6 6', stroke: 'currentColor', 'stroke-width': 1.8, 'stroke-linecap': 'round')
      ])
    end
  end

  # French typography: non-breaking spaces before ; : ! ? » and after «, so they never start a line
  def typo_fr(text)
    text.to_s.gsub(/ ([;:!?»])/, "\u00A0\\1").gsub(/« /, "«\u00A0")
  end

  # Page-specific JSON-LD nodes (DefinedTerm, FAQPage…), added by views and output in the head with the site's
  def add_structured_data(node)
    (@structured_data ||= []) << node
    nil
  end

  # Breadcrumb trail after the home page: [name, path] pairs, the last one being the current page (path optional).
  # Shown as links and published as BreadcrumbList JSON-LD.
  def breadcrumb(*items)
    trail = [['Théorie musicale', root_path]] + items
    add_structured_data('@type' => 'BreadcrumbList', 'itemListElement' => trail.each_with_index.map do |(name, path), index|
      { '@type' => 'ListItem', 'position' => index + 1, 'name' => name, 'item' => ("#{request.base_url}#{path}" if path) }.compact
    end)
    tag.ol(class: 'breadcrumb') do
      safe_join(trail.each_with_index.map do |(name, path), index|
        current = index == trail.size - 1
        tag.li(current ? name : link_to(name, path), class: ['breadcrumb-item', ('active' if current)], aria: { current: ('page' if current) })
      end)
    end
  end

  # DefinedTerm for a chord, mode, interval or note page: the term, its definition and the set it belongs to
  def add_defined_term(name:, description:, url:, set_name:, set_url:, code: nil, alternate_names: [])
    add_structured_data({
      '@type' => 'DefinedTerm', 'name' => name, 'description' => description, 'url' => url, 'inLanguage' => 'fr-FR',
      'termCode' => code, 'alternateName' => alternate_names.presence,
      'inDefinedTermSet' => { '@type' => 'DefinedTermSet', 'name' => set_name, 'url' => set_url }
    }.compact)
  end

  # JSON-LD describing the site and its author (E-E-A-T, link with camilleroux.com), and the page's own nodes
  def structured_data
    {
      '@context' => 'https://schema.org',
      '@graph' => (@structured_data || []) + [
        {
          '@type' => 'WebSite', '@id' => "#{root_url}#website", 'name' => 'Théorie musicale', 'url' => root_url,
          'inLanguage' => 'fr-FR', 'author' => { '@id' => AUTHOR_ID }, 'publisher' => { '@id' => AUTHOR_ID }
        },
        {
          '@type' => 'Person', '@id' => AUTHOR_ID, 'name' => 'Camille Roux', 'url' => 'https://www.camilleroux.com/',
          'image' => AUTHOR_PHOTO_URL, 'jobTitle' => 'Entrepreneur et développeur, co-fondateur de Human Coders',
          'worksFor' => { '@type' => 'Organization', 'name' => 'Human Coders', 'url' => 'https://www.humancoders.com/' },
          'knowsAbout' => ['Théorie musicale', 'Jazz', 'Guitare', 'Développement web'],
          # Same @id as the Person on www.camilleroux.com: keep both in sync, Wikidata first
          'sameAs' => [
            'https://www.wikidata.org/wiki/Q141371390', 'https://art.camilleroux.com/', 'https://music.camilleroux.com/',
            'https://www.humancoders.com/formateurs/camille-roux', 'https://www.linkedin.com/in/camilleroux',
            'https://x.com/CamilleRoux', 'https://bsky.app/profile/camilleroux.com', 'https://mastodon.social/@camilleroux',
            'https://github.com/camilleroux'
          ]
        }
      ]
    }
  end
end
