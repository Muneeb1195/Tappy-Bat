extends Control

class_name PauseMenu

@onready var exit_button: TextureButton = $TextureRect/MarginContainer/HBoxContainer/ExitButton
@onready var main_menu: TextureButton = $TextureRect/MarginContainer/HBoxContainer/MainMenu
@onready var resume: TextureButton = %ResumeButton
@onready var restart: TextureButton = %RestartButton
@onready var settings: TextureButton = %SettingsButton
