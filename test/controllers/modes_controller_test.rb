require 'test_helper'

class ModesControllerTest < ActionDispatch::IntegrationTest
  test 'should show mode' do
    scale = Scale.first
    mode = scale.modes.first
    get "/gammes/#{scale.slug}/modes/#{mode.slug}"
    assert_response :success
  end

  test 'should suggest a book with a sponsored affiliate link' do
    get '/gammes/majeure/modes/dorien'
    assert_select '.further-reading a[rel=?][href=?]', 'sponsored noopener', 'https://www.amazon.fr/dp/2907891030?tag=theoriemusicale-21'
    assert_select '.further-reading', /lien affilié/
    assert_select '.further-reading a[data-umami-event=amazon]'
  end

  test 'should use searched names in titles' do
    get '/tonalite/d/gammes/mineure-harmonique/modes/mineure-harmonique'
    assert_select 'title', 'Gamme de ré mineur harmonique : notes et piano | Théorie musicale'

    get '/tonalite/bb/gammes/majeure/modes/dorien'
    assert_select 'title', 'Mode do dorien : notes et piano | Théorie musicale'
  end

  test 'should name the keys of the selector after the tonic of the mode' do
    get '/tonalite/f/gammes/majeure/modes/dorien'
    assert_select 'title', /Mode sol dorien/
    assert_select '.key-selector .active a[aria-current=page]', 'G'
    assert_select '.key-selector a[href=?]', '/tonalite/eb/gammes/majeure/modes/dorien', text: 'F'

    get '/gammes/majeure/modes/dorien'
    assert_select '.key-selector .active a', 'D'
    assert_select '.key-selector a[href=?]', '/tonalite/bb/gammes/majeure/modes/dorien', text: 'C'
  end

  test 'should render piano diagram' do
    get '/tonalite/d/gammes/mineure-harmonique/modes/mineure-harmonique/piano.svg'
    assert_response :success
    assert_equal 'image/svg+xml', response.media_type
  end

  test 'should define the mode and the chords it goes with' do
    get '/tonalite/bb/gammes/majeure/modes/dorien'
    assert_select '.detail-intro', /Le mode do dorien compte 7 notes[[:space:]]: do, ré, mi♭, fa, sol, la et si♭\. C'est le 2e mode de la gamme majeure/
    assert_select '.detail-intro', /improviser sur Cm, Cm7/
  end

  test 'the phrygian mode page presents the mode in the 12 keys' do
    get '/gammes/majeure/modes/phrygien'
    assert_response :success
    assert_select 'title', 'Mode phrygien : notes, intervalles et piano | Théorie musicale'
    assert_select 'meta[name=description][content^=?]', 'Le mode phrygien, 3e mode de la gamme majeure, est un mode mineur'
    assert_select '#phrygien-tonalites tbody tr', 12
    assert_select '#phrygien-tonalites a[href=?]', '/tonalite/ab/gammes/majeure/modes/phrygien', text: 'Do phrygien'
    assert_select '#phrygien-tonalites a[href=?]', '/gammes/majeure/modes/phrygien', text: 'Mi phrygien'
    assert_select '#phrygien-tonalites a[href=?]', '/tonalite/b/gammes/majeure/modes/phrygien', text: 'Ré dièse phrygien'
    assert_select 'a[href=?]', '/gammes/mineure-harmonique/modes/mixolydien-9-13'

    get '/tonalite/ab/gammes/majeure/modes/phrygien'
    assert_select '#phrygien-definition', 0
    assert_select 'title', /\AMode do phrygien : notes et piano/
  end

  test 'the major pentatonic page covers guitar and the 12 keys' do
    get '/gammes/pentatonique/modes/pentatonique-majeure'
    assert_response :success
    assert_select 'title', 'Gamme pentatonique majeure : notes et guitare | Théorie musicale'
    assert_select '#pentatonique-majeure-guitare tbody tr', 6
    assert_select '#pentatonique-majeure-tonalites tbody tr', 12
    assert_select '#pentatonique-majeure-tonalites a[href=?]', '/tonalite/g/gammes/pentatonique/modes/pentatonique-majeure'
    assert_select '#pentatonique-majeure-tonalites a[href=?]', '/gammes/pentatonique/modes/pentatonique-mineure', text: 'Am'

    get '/tonalite/g/gammes/pentatonique/modes/pentatonique-majeure'
    assert_select '#pentatonique-majeure-definition', 0
  end
end
