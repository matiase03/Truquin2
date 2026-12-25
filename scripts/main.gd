extends Control

const SUITS = ["Espadas", "Bastos", "Oros", "Copas"]
const SUIT_SYMBOLS = {"Espadas":"♠", "Bastos":"♣", "Oros":"♦", "Copas":"♥"}
const RANKS = [1,2,3,4,5,6,7,10,11,12]
const RANK_NAMES = {1:"1",2:"2",3:"3",4:"4",5:"5",6:"6",7:"7",10:"10",11:"11",12:"12"}
const TRUCO_ORDER = {
    "1_Espadas":14, "1_Bastos":13, "7_Espadas":12, "7_Oros":11,
    "3_Espadas":10, "3_Bastos":10, "3_Oros":10, "3_Copas":10,
    "2_Espadas":9, "2_Bastos":9, "2_Oros":9, "2_Copas":9,
    "1_Oros":8, "1_Copas":8,
    "12_Espadas":7, "12_Bastos":7, "12_Oros":7, "12_Copas":7,
    "11_Espadas":6, "11_Bastos":6, "11_Oros":6, "11_Copas":6,
    "10_Espadas":5, "10_Bastos":5, "10_Oros":5, "10_Copas":5,
    "7_Bastos":4, "7_Copas":4,
    "6_Espadas":3, "6_Bastos":3, "6_Oros":3, "6_Copas":3,
    "5_Espadas":2, "5_Bastos":2, "5_Oros":2, "5_Copas":2,
    "4_Espadas":1, "4_Bastos":1, "4_Oros":1, "4_Copas":1
}

var screen = "menu"
var player_name = "Viajero"
var opponent_name = "El Viejo"
var opponent_index = 0
var opponents = [
    {"name":"El Viejo", "title":"El último paisano", "intro":"Dicen que nadie le ganó una partida limpia. Él asegura que la suerte siempre encuentra el camino de regreso.", "style":"cauto", "color":Color("#b5a17d")},
    {"name":"La Colorada", "title":"La sonrisa torcida", "intro":"Juega rápido, habla más rápido todavía y nunca deja que el silencio dure demasiado.", "style":"agresivo", "color":Color("#b85b43")},
    {"name":"El Pulpero", "title":"Dueño de las sombras", "intro":"Conoce las historias de todos los que cruzan su puerta. También conoce sus secretos.", "style":"calculador", "color":Color("#8b79a9")}
]
var deck:Array = []
var player_hand:Array = []
var ai_hand:Array = []
var player_score = 0
var ai_score = 0
var player_tricks = 0
var ai_tricks = 0
var trick_number = 1
var player_card = {}
var ai_card = {}
var player_played:Array = []
var ai_played:Array = []
var player_envido = 0
var ai_envido = 0
var truco_level = 1
var hand_over = false
var waiting_response = false
var envido_called = false
var log_lines:Array = []
var rng = RandomNumberGenerator.new()

var root_box:VBoxContainer
var header_label:Label
var content:VBoxContainer
var footer:HBoxContainer
var status_label:Label
var music_player:AudioStreamPlayer

func _ready():
    rng.randomize()
    _build_shell()
    _show_menu()
    _start_music()

func _start_music():
    var stream = load("res://assets/audio/ambience.wav")
    if stream:
        music_player = AudioStreamPlayer.new()
        music_player.stream = stream
        music_player.volume_db = -18
        music_player.bus = "Master"
        add_child(music_player)
        music_player.play()

func _build_shell():
    var bg = TextureRect.new()
    bg.texture = load("res://assets/art/background.svg")
    bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    bg.stretch_mode = TextureRect.STRETCH_SCALE
    bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(bg)

    var shade = ColorRect.new()
    shade.color = Color(0.025,0.018,0.018,0.42)
    shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(shade)

    root_box = VBoxContainer.new()
    root_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    root_box.add_theme_constant_override("separation", 12)
    root_box.add_theme_constant_override("margin_left", 22)
    root_box.add_theme_constant_override("margin_right", 22)
    root_box.add_theme_constant_override("margin_top", 24)
    root_box.add_theme_constant_override("margin_bottom", 20)
    add_child(root_box)

    header_label = Label.new()
    header_label.text = "SOMBRAS DEL DESTINO"
    header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    header_label.add_theme_font_size_override("font_size", 24)
    header_label.add_theme_color_override("font_color", Color("#e4c99b"))
    root_box.add_child(header_label)

    var line = HSeparator.new()
    root_box.add_child(line)

    content = VBoxContainer.new()
    content.size_flags_vertical = Control.SIZE_EXPAND_FILL
    content.add_theme_constant_override("separation", 12)
    root_box.add_child(content)

    status_label = Label.new()
    status_label.text = "Una partida puede cambiarlo todo."
    status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    status_label.add_theme_color_override("font_color", Color("#d7c7ae"))
    status_label.add_theme_font_size_override("font_size", 14)
    root_box.add_child(status_label)

func _clear_content():
    for child in content.get_children():
        child.queue_free()

func _label(text:String, size:int=18, color:Color=Color("#eee0c7"), centered:bool=true) -> Label:
    var l = Label.new()
    l.text = text
    l.add_theme_font_size_override("font_size", size)
    l.add_theme_color_override("font_color", color)
    l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
    if centered:
        l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    return l

func _button(text:String, callback:Callable, accent:bool=false) -> Button:
    var b = Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(0, 54)
    b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    b.add_theme_font_size_override("font_size", 18)
    b.add_theme_color_override("font_color", Color("#f4e8d1"))
    var normal = StyleBoxFlat.new()
    normal.bg_color = Color("#512a27") if accent else Color("#24201f")
    normal.border_color = Color("#bd8b4c") if accent else Color("#695342")
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(8)
    normal.content_margin_left = 12
    normal.content_margin_right = 12
    normal.content_margin_top = 8
    normal.content_margin_bottom = 8
    b.add_theme_stylebox_override("normal", normal)
    var hover = normal.duplicate()
    hover.bg_color = Color("#713b32") if accent else Color("#39302a")
    b.add_theme_stylebox_override("hover", hover)
    b.pressed.connect(callback)
    return b

func _panel() -> PanelContainer:
    var p = PanelContainer.new()
    var s = StyleBoxFlat.new()
    s.bg_color = Color(0.055,0.045,0.04,0.88)
    s.border_color = Color("#806344")
    s.set_border_width_all(1)
    s.set_corner_radius_all(10)
    s.content_margin_left = 14
    s.content_margin_right = 14
    s.content_margin_top = 12
    s.content_margin_bottom = 12
    p.add_theme_stylebox_override("panel",s)
    return p

func _show_menu():
    screen = "menu"
    _clear_content()
    content.add_child(_label("La pulpería de los que no vuelven", 25, Color("#e3bd82")))
    var art = TextureRect.new()
    art.texture = load("res://assets/art/pulperia.svg")
    art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
    art.custom_minimum_size = Vector2(0, 310)
    content.add_child(art)
    content.add_child(_label("En el camino viejo hay una pulpería que no figura en ningún mapa. Esta noche, alguien te espera para jugar.", 17))
    content.add_child(_button("COMENZAR HISTORIA", _begin_story, true))
    content.add_child(_button("CONTINUAR CAMPAÑA", _continue_story))
    content.add_child(_button("CÓMO SE JUEGA", _show_help))
    content.add_child(_button("Créditos y proyecto", _show_credits))
    status_label.text = "Truco argentino · Un jugador · Sin conexión"

func _begin_story():
    opponent_index = 0
    player_score = 0
    ai_score = 0
    _show_intro()

func _continue_story():
    var cfg = ConfigFile.new()
    if cfg.load("user://campaign.cfg") == OK:
        opponent_index = clampi(int(cfg.get_value("story", "opponent_index", 0)), 0, opponents.size()-1)
    else:
        opponent_index = 0
    _show_intro()

func _save_campaign():
    var cfg = ConfigFile.new()
    cfg.set_value("story", "opponent_index", opponent_index)
    cfg.save("user://campaign.cfg")

func _show_intro():
    screen = "story"
    var op = opponents[opponent_index]
    _clear_content()
    content.add_child(_label("CAPÍTULO %d" % (opponent_index+1), 16, Color("#bd8b4c")))
    content.add_child(_label(op.title, 30, Color("#e5c99a")))
    var portrait = TextureRect.new()
    portrait.texture = load("res://assets/art/rival_%d.svg" % opponent_index)
    portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
    portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CONTAINED
    portrait.custom_minimum_size = Vector2(0, 300)
    content.add_child(portrait)
    content.add_child(_label(op.intro, 18))
    content.add_child(_label("Rival: "+op.name, 16, op.color))
    content.add_child(_button("SENTARSE A JUGAR", _start_match, true))
    content.add_child(_button("VOLVER A LA PULPERÍA", _show_menu))
    status_label.text = "La noche recién empieza."

func _show_help():
    _clear_content()
    content.add_child(_label("REGLAS RÁPIDAS", 26, Color("#e3bd82")))
    var txt = "Se juega a 30 puntos. Cada jugador recibe 3 cartas y se disputan hasta 3 bazas. Gana la mano quien gana 2 bazas (o la primera si la segunda empata, según quién ganó la primera).\n\nENVIDO: se canta antes de jugar la primera carta. Dos cartas del mismo palo suman 20 más sus valores; las figuras valen cero. Si no tenés dos del mismo palo, cuenta tu carta más alta.\n\nTRUCO: sube el valor de la mano de 1 a 2, 3 y 4 puntos. El rival puede aceptar o rechazar.\n\nJerarquía: 1 de espadas, 1 de bastos, 7 de espadas, 7 de oros, todos los 3, todos los 2, 1 de oros/copas, figuras 12-11-10, 7 de copas/bastos, 6, 5 y 4."
    var p = _panel()
    p.add_child(_label(txt, 15, Color("#e5d9c5"), false))
    content.add_child(p)
    content.add_child(_button("VOLVER", _show_menu))
    status_label.text = "Reglas simplificadas para esta primera versión."

func _show_credits():
    _clear_content()
    content.add_child(_label("SOMBRAS DEL DESTINO", 27, Color("#e3bd82")))
    content.add_child(_label("Prototipo original de truco argentino.\nArte vectorial original de esta demo.\nMúsica ambiental generada para el prototipo.\n\nHecho para experimentar con una aventura narrativa de cartas.", 17))
    content.add_child(_button("VOLVER", _show_menu))
    status_label.text = "Versión de prueba 0.1"

func _new_deck():
    deck.clear()
    for suit in SUITS:
        for rank in RANKS:
            deck.append({"rank":rank, "suit":suit, "key":"%d_%s" % [rank,suit]})
    deck.shuffle()

func _start_match():
    screen = "match"
    player_score = 0
    ai_score = 0
    _deal_hand()
    _render_match("Tu turno. Elegí una carta.")

func _deal_hand():
    _new_deck()
    player_hand = [deck.pop_back(),deck.pop_back(),deck.pop_back()]
    ai_hand = [deck.pop_back(),deck.pop_back(),deck.pop_back()]
    player_hand.sort_custom(func(a,b): return _card_power(a) > _card_power(b))
    ai_hand.sort_custom(func(a,b): return _card_power(a) > _card_power(b))
    player_tricks = 0
    ai_tricks = 0
    trick_number = 1
    player_card = {}
    ai_card = {}
    player_played.clear()
    ai_played.clear()
    truco_level = 1
    hand_over = false
    waiting_response = false
    envido_called = false
    player_envido = _envido_value(player_hand)
    ai_envido = _envido_value(ai_hand)
    log_lines = ["Se reparten las cartas. La mesa queda en silencio."]

func _card_power(card:Dictionary) -> int:
    return int(TRUCO_ORDER.get(card.key,0))

func _card_value(card:Dictionary) -> int:
    return 0 if card.rank >= 10 else int(card.rank)

func _envido_value(hand:Array) -> int:
    var best = 0
    for suit in SUITS:
        var values = []
        for c in hand:
            if c.suit == suit:
                values.append(_card_value(c))
        if values.size() >= 2:
            values.sort()
            best = max(best, 20 + values[values.size()-1] + values[values.size()-2])
    if best == 0:
        for c in hand:
            best = max(best, _card_value(c))
    return best

func _card_text(card:Dictionary) -> String:
    return "%s\n%s" % [RANK_NAMES[card.rank], SUIT_SYMBOLS[card.suit]]

func _card_color(card:Dictionary) -> Color:
    return Color("#c75c4c") if card.suit in ["Oros","Copas"] else Color("#282521")

func _render_match(message:String=""):
    screen = "match"
    _clear_content()
    var scores = _panel()
    scores.add_child(_label("%s   %d     —     %d   %s" % ["VOS",player_score,ai_score,opponents[opponent_index].name.to_upper()], 19, Color("#e3bd82")))
    content.add_child(scores)
    content.add_child(_label("BAZA %d  ·  TUS BAZAS %d  ·  BAZAS RIVAL %d" % [trick_number,player_tricks,ai_tricks], 14, Color("#cbbba0")))
    content.add_child(_label(opponents[opponent_index].name, 23, Color("#e3bd82")))
    var rival_cards = HBoxContainer.new()
    rival_cards.alignment = BoxContainer.ALIGNMENT_CENTER
    for i in range(ai_hand.size()):
        var back = _card_button("✦", Callable(), false)
        back.disabled = true
        rival_cards.add_child(back)
    content.add_child(rival_cards)
    content.add_child(_label("MESA", 13, Color("#bd8b4c")))
    var table = _panel()
    var table_row = HBoxContainer.new()
    table_row.alignment = BoxContainer.ALIGNMENT_CENTER
    table_row.add_theme_constant_override("separation", 18)
    table_row.add_child(_played_card_view(ai_card))
    table_row.add_child(_played_card_view(player_card))
    table.add_child(table_row)
    content.add_child(table)
    content.add_child(_label(message, 16, Color("#f0d8ad")))
    var hand_row = HBoxContainer.new()
    hand_row.alignment = BoxContainer.ALIGNMENT_CENTER
    hand_row.add_theme_constant_override("separation", 8)
    for i in range(player_hand.size()):
        var c = player_hand[i]
        var b = _card_button(_card_text(c), Callable(self,"_play_card").bind(i), true)
        b.add_theme_color_override("font_color", _card_color(c))
        hand_row.add_child(b)
    content.add_child(_label("TUS CARTAS", 13, Color("#bd8b4c")))
    content.add_child(hand_row)
    var actions = GridContainer.new()
    actions.columns = 2
    actions.add_child(_button("ENVIDO", _call_envido))
    actions.add_child(_button("TRUCO", _call_truco, true))
    actions.add_child(_button("VER REGLAS", _show_help))
    actions.add_child(_button("ABANDONAR", _show_menu))
    content.add_child(actions)
    status_label.text = "Envido rival: desconocido · La suerte está echada."

func _card_button(text:String, callback:Callable, active:bool) -> Button:
    var b = Button.new()
    b.text = text
    b.custom_minimum_size = Vector2(92, 128) if active else Vector2(62, 82)
    b.add_theme_font_size_override("font_size", 25 if active else 20)
    b.add_theme_color_override("font_color", Color("#25211d"))
    var s = StyleBoxFlat.new()
    s.bg_color = Color("#e6d8b9") if active else Color("#30251f")
    s.border_color = Color("#b78b50")
    s.set_border_width_all(2)
    s.set_corner_radius_all(7)
    b.add_theme_stylebox_override("normal",s)
    var h = s.duplicate()
    h.bg_color = Color("#f4e7c9")
    b.add_theme_stylebox_override("hover",h)
    b.disabled = not active
    if active:
        b.pressed.connect(callback)
    return b

func _played_card_view(card:Dictionary) -> Control:
    if card.is_empty():
        var empty = PanelContainer.new()
        empty.custom_minimum_size = Vector2(105,130)
        return empty
    var b = _card_button(_card_text(card), Callable(), false)
    b.custom_minimum_size = Vector2(105,130)
    b.add_theme_color_override("font_color", _card_color(card))
    return b

func _play_card(index:int):
    if hand_over or waiting_response or index >= player_hand.size():
        return
    player_card = player_hand.pop_at(index)
    log_lines.append("Jugaste el %s de %s." % [RANK_NAMES[player_card.rank],player_card.suit])
    _ai_play_card()
    _resolve_trick()

func _ai_play_card():
    if ai_hand.is_empty():
        return
    var chosen = 0
    if opponents[opponent_index].style == "agresivo" and player_card.is_empty():
        chosen = rng.randi_range(0,ai_hand.size()-1)
    elif not player_card.is_empty():
        var winning = []
        for i in range(ai_hand.size()):
            if _card_power(ai_hand[i]) > _card_power(player_card):
                winning.append(i)
        if winning.size() > 0:
            chosen = winning[winning.size()-1]
        else:
            chosen = ai_hand.size()-1
    else:
        chosen = ai_hand.size()-1
    ai_card = ai_hand.pop_at(chosen)
    log_lines.append("%s juega una carta." % opponents[opponent_index].name)

func _resolve_trick():
    var p = _card_power(player_card)
    var a = _card_power(ai_card)
    if p > a:
        player_tricks += 1
        log_lines.append("La baza es tuya.")
    elif a > p:
        ai_tricks += 1
        log_lines.append("%s se lleva la baza." % opponents[opponent_index].name)
    else:
        log_lines.append("La baza queda parda.")
    player_played.append(player_card)
    ai_played.append(ai_card)
    if player_tricks >= 2 or ai_tricks >= 2 or trick_number >= 3:
        _finish_hand()
        return
    trick_number += 1
    player_card = {}
    ai_card = {}
    _render_match("La baza terminó. Seguís jugando.")

func _finish_hand():
    hand_over = true
    var winner = ""
    if player_tricks > ai_tricks:
        winner = "player"
    elif ai_tricks > player_tricks:
        winner = "ai"
    elif player_tricks == 1:
        winner = "player"
    else:
        winner = "ai"
    var points = truco_level
    if winner == "player":
        player_score += points
        log_lines.append("Ganaste la mano: +%d puntos." % points)
    else:
        ai_score += points
        log_lines.append("Perdiste la mano: el rival suma %d." % points)
    _render_hand_result(winner,points)

func _render_hand_result(winner:String,points:int):
    _clear_content()
    content.add_child(_label("MANO TERMINADA", 18, Color("#bd8b4c")))
    content.add_child(_label("¡GANASTE!" if winner=="player" else "LA CASA SE QUEDA CON LA MANO", 27, Color("#e3bd82")))
    content.add_child(_label("%s %d  —  %d %s" % ["VOS",player_score,ai_score,opponents[opponent_index].name.to_upper()], 22))
    var p = _panel()
    var summary = "La mano valió %d punto(s).\nTus bazas: %d · Bazas del rival: %d\n\n" % [points,player_tricks,ai_tricks]
    summary += "\n".join(log_lines.slice(max(0,log_lines.size()-5),log_lines.size()))
    p.add_child(_label(summary,16,Color("#e5d9c5"),false))
    content.add_child(p)
    if player_score >= 30:
        content.add_child(_label("LA NOCHE TE PERTENECE", 22, Color("#d8b36f")))
        content.add_child(_button("CONTINUAR LA HISTORIA", _advance_story, true))
    elif ai_score >= 30:
        content.add_child(_label("La partida se perdió. Pero la pulpería siempre ofrece revancha.", 17))
        content.add_child(_button("VOLVER A INTENTAR", _start_match, true))
    else:
        content.add_child(_button("REPARTIR DE NUEVO", _deal_and_render, true))
        content.add_child(_button("RETIRARSE", _show_menu))
    status_label.text = "Puntos de la partida: primero en llegar a 30."

func _deal_and_render():
    _deal_hand()
    _render_match("Nueva mano. Elegí tu primera carta.")

func _call_envido():
    if hand_over or envido_called or trick_number != 1 or player_played.size() > 0:
        _render_match("El envido ya no puede cantarse en esta mano.")
        return
    envido_called = true
    var accept = ai_envido >= 24 or rng.randf() < 0.38
    if accept:
        var player_wins = player_envido > ai_envido
        var points = 2
        if player_wins:
            player_score += points
            log_lines.append("Ganaste el envido con %d contra %d." % [player_envido,ai_envido])
            _render_match("¡Tu envido es mejor! Sumás 2 puntos.")
        else:
            ai_score += points
            log_lines.append("El rival gana el envido (%d contra %d)." % [ai_envido,player_envido])
            _render_match("El rival gana el envido. Sumó 2 puntos.")
    else:
        player_score += 1
        log_lines.append("El rival no quiso el envido. Sumás 1 punto.")
        _render_match("No quiso. Sumás 1 punto.")
    if player_score >= 30 or ai_score >= 30:
        _render_game_end()

func _call_truco():
    if hand_over or waiting_response:
        return
    if truco_level >= 4:
        _render_match("Ya está cantado el vale cuatro.")
        return
    var next_level = truco_level + 1
    var accept_chance = 0.72
    if opponents[opponent_index].style == "cauto":
        accept_chance = 0.62
    elif opponents[opponent_index].style == "agresivo":
        accept_chance = 0.85
    if rng.randf() <= accept_chance:
        truco_level = next_level
        log_lines.append("Cantaste %s. El rival quiso." % ["truco","retruco","vale cuatro"][next_level-2])
        _render_match("¡Quiso! La mano ahora vale %d puntos." % truco_level)
    else:
        player_score += truco_level
        log_lines.append("El rival no quiso el truco.")
        _render_match("No quiso. Sumás %d punto(s)." % truco_level)
    if player_score >= 30 or ai_score >= 30:
        _render_game_end()

func _render_game_end():
    _clear_content()
    var won = player_score >= 30
    content.add_child(_label("PARTIDA TERMINADA", 18, Color("#bd8b4c")))
    content.add_child(_label("¡GANASTE LA PARTIDA!" if won else "EL VIEJO SE QUEDA CON LA PARTIDA", 27, Color("#e3bd82")))
    content.add_child(_label("VOS %d  —  %d %s" % [player_score, ai_score, opponents[opponent_index].name.to_upper()], 22))
    if won:
        content.add_child(_button("CONTINUAR LA HISTORIA", _advance_story, true))
    else:
        content.add_child(_button("VOLVER A INTENTAR", _start_match, true))
    content.add_child(_button("VOLVER A LA PULPERÍA", _show_menu))
    status_label.text = "La partida llegó a los 30 puntos."

func _advance_story():
    if opponent_index < opponents.size()-1:
        opponent_index += 1
        _save_campaign()
        player_score = 0
        ai_score = 0
        _show_intro()
    else:
        opponent_index = 0
        _save_campaign()
        _clear_content()
        content.add_child(_label("FIN DEL PRIMER CAMINO", 28, Color("#e3bd82")))
        content.add_child(_label("La puerta de la pulpería se abre. Afuera, el camino sigue bajo una luna inmóvil.\n\nEsto es apenas el comienzo…",18))
        content.add_child(_button("VOLVER AL MENÚ", _show_menu, true))
    status_label.text = "La historia continúa."

func _notification(what):
    if what == NOTIFICATION_WM_GO_BACK_REQUEST:
        _show_menu()
