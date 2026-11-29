Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check

  root 'welcome#index'

  get 'llms.txt' => 'llms#show', as: :llms, format: false
  get 'sitemap.xml' => 'sitemaps#show', as: :sitemap, format: false

  # Umami relay (see StatsController)
  get 'stats/lumen.js' => 'stats#relay', format: false
  post 'stats/api/lumen.json' => 'stats#relay', format: false

  resources :keys, only: [:show], path: 'tonalite' do
    resources :chords, only: [:index, :show], path: 'accords' do
      get 'guitare-:position', action: :guitar, on: :member, as: :guitar, format: true, constraints: {position: /[1-3]/, format: 'svg'}
      get 'piano', action: :piano, on: :member, as: :piano, format: true, constraints: {format: 'svg'}
    end

    resources :intervals, only: [:show], path: 'intervalles' do
      get 'piano', action: :piano, on: :member, as: :piano, format: true, constraints: {format: 'svg'}
    end

    resources :scales, only: [:index, :show], path: 'gammes' do
      resources :modes, only: [:index, :show], path: 'modes' do
        get 'piano', action: :piano, on: :member, as: :piano, format: true, constraints: {format: 'svg'}
      end
    end
  end

  resources :scales, only: [:index, :show], path: 'gammes' do
    resources :modes, only: [:index, :show] do
      get 'piano', action: :piano, on: :member, as: :piano, format: true, constraints: {format: 'svg'}
    end
  end

  resources :chords, only: [:index, :show], path: 'accords' do
    get 'guitare-:position', action: :guitar, on: :member, as: :guitar, format: true, constraints: {position: /[1-3]/, format: 'svg'}
    get 'piano', action: :piano, on: :member, as: :piano, format: true, constraints: {format: 'svg'}
  end

  resources :intervals, only: [:index, :show], path: 'intervalles' do
    get 'piano', action: :piano, on: :member, as: :piano, format: true, constraints: {format: 'svg'}
  end

  resources :progressions, only: [:index, :show]
  get 'cycle-des-quintes' => 'circle_of_fifths#show', as: :circle_of_fifths
  get 'reconnaitre-les-intervalles' => 'ear_training#show', as: :ear_training

  get 'recherche' => 'search#show', as: :search

  resources :notes, only: [:index, :show] do
    get 'piano', action: :piano, on: :member, as: :piano, format: true, constraints: {format: 'svg'}
  end

  # Old links in uppercase (/Accords, /tonalite/G/accords/Mineur-7): Rails routes are case-sensitive.
  # Only paths with an uppercase letter reach this route, interval slugs (3M-tierce+majeure) match their own route first.
  get '*path', to: 'redirects#lowercase', format: false, constraints: ->(request) { request.path.match?(/[A-Z]/) }
end
