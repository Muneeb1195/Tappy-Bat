extends Control

class_name PauseMenu

@onready var exit_button: Button = $TextureRect/RootVBox/HBoxContainer/ExitButton
@onready var main_menu: Button = $TextureRect/RootVBox/HBoxContainer/MainMenu
@onready var resume: Button = %ResumeButton
@onready var restart: Button = %RestartButton
@onready var settings: Button = %SettingsButton
