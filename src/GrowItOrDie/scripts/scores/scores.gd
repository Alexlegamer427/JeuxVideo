extends Node

const DOSSIER := "user://save/"
const FICHIER := "leaderboard.tres"
const MAX_ENTREES := 10

var temps := 0.0
var dernier_temps := 0.0        # temps de la dernière partie terminée
var en_cours := false
var classement := LeaderboardData.new()

func _ready() -> void:
	charger()

func _process(delta: float) -> void:
	if en_cours:
		temps += delta

func demarrer() -> void:
	temps = 0.0
	en_cours = true

func terminer() -> void:
	en_cours = false
	dernier_temps = temps

func formater(t: float) -> String:
	var minutes := floori(t / 60.0)
	var secondes := floori(fmod(t, 60.0))
	var centiemes := floori(fmod(t, 1.0) * 100.0)
	return "%02d:%02d.%02d" % [minutes, secondes, centiemes]

# Renvoie le rang (1 = meilleur), ou -1 si hors du top
func ajouter_score(nom: String, p_temps: float) -> int:
	var e := ScoreEntry.new(nom, p_temps)
	e.date = Time.get_date_string_from_system()
	classement.entrees.append(e)
	classement.entrees.sort_custom(func(a, b): return a.temps < b.temps)
	if classement.entrees.size() > MAX_ENTREES:
		classement.entrees.resize(MAX_ENTREES)
	sauvegarder()
	var rang := classement.entrees.find(e)
	return rang + 1 if rang >= 0 else -1

func sauvegarder() -> void:
	var err := DirAccess.make_dir_recursive_absolute(DOSSIER)
	if err != OK:
		push_error("Impossible de créer le dossier de sauvegarde : " + str(err))
		return
	err = ResourceSaver.save(classement, DOSSIER.path_join(FICHIER))
	if err != OK:
		push_error("Erreur lors de la sauvegarde du classement : " + str(err))

func charger() -> void:
	var chemin := DOSSIER.path_join(FICHIER)
	if not ResourceLoader.exists(chemin):
		return
	var data := ResourceLoader.load(chemin) as LeaderboardData
	if data:
		classement = data.duplicate(true)  
		
const NOMS := ["Radis", "Navet", "Poireau", "Carotte", "Courge", "Fermier", "Semis", "Betterave", "Aubergine", "Fourmi"]

func nom_aleatoire() -> String:
	var existants := classement.entrees.map(func(e): return e.nom)
	var nom := ""
	for i in 20:
		nom = "%s%02d" % [NOMS.pick_random(), randi_range(1, 99)]
		if nom not in existants:
			break
	return nom
