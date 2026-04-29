extends Control

@onready var url_input: LineEdit = %UrlInput
@onready var output_view: RichTextLabel = %OutputView
@onready var status_label: Label = %StatusLabel
@onready var adblock_toggle: CheckButton = %AdBlockToggle
@onready var ultra_toggle: CheckButton = %UltraToggle
@onready var vpn_toggle: CheckButton = %VpnToggle
@onready var request: HTTPRequest = $HTTPRequest

var history: PackedStringArray = []

func _ready() -> void:
	status_label.text = "Pronto"
	output_view.text = "Void Browser inicializado."
	request.request_completed.connect(_on_request_completed)

func _on_go_button_pressed() -> void:
	var raw_url := url_input.text.strip_edges()
	if raw_url.is_empty():
		status_label.text = "Informe uma URL"
		return

	var final_url := _normalize_url(raw_url)
	if not ultra_toggle.button_pressed:
		history.append(final_url)

	status_label.text = "Carregando %s" % final_url
	var err := request.request(final_url)
	if err != OK:
		status_label.text = "Erro ao iniciar requisição: %d" % err

func _on_request_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS:
		status_label.text = "Falha de rede: %d" % result
		return

	var text := body.get_string_from_utf8()
	if adblock_toggle.button_pressed:
		text = _sanitize_ads(text)

	output_view.text = text.left(12000)
	status_label.text = "HTTP %d | %d bytes" % [response_code, body.size()]

func _on_clear_session_pressed() -> void:
	history.clear()
	output_view.text = "Sessão limpa."
	status_label.text = "Dados de sessão apagados"

func _on_ultra_toggle_toggled(toggled_on: bool) -> void:
	if toggled_on:
		history.clear()
		status_label.text = "Ultra anônimo ativo (sem histórico)"
	else:
		status_label.text = "Ultra anônimo desativado"

func _on_vpn_toggle_toggled(toggled_on: bool) -> void:
	if toggled_on:
		status_label.text = "VPN conceitual ativa"
	else:
		status_label.text = "VPN conceitual inativa"

func _normalize_url(raw_url: String) -> String:
	if raw_url.begins_with("http://") or raw_url.begins_with("https://"):
		return raw_url
	return "https://%s" % raw_url

func _sanitize_ads(html: String) -> String:
	var sanitized := html
	var markers := ["adserver", "doubleclick", "banner", "sponsored"]
	for marker in markers:
		sanitized = sanitized.replace(marker, "[blocked]")
	return sanitized
