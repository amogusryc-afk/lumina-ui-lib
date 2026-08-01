Водяной знак (Watermark):
Настраивается вызовом функции создания водяного знака с передачей имени меню:  

LuaLibrary:CreateWatermark(MenuName)

Главное окно (Window):
Создается через метод CreateWindow с передачей конфигурационной таблицы:  

Lualocal Window = Library:CreateWindow({
    Name = "nameui" -- Название окна
})

Вкладки (Tabs):
Настраиваются через метод CreateTab с указанием имени и иконки:  

Lualocal Combat = Window:CreateTab({
    Name = "Combat",
    Icon = "swords" 
})

Подвкладки (SubTabs):
Задаются методом CreateSubTab внутри созданной вкладки:  

Lualocal Weapons = Combat:CreateSubTab("Weapons")

Секции (Sections):
Настраиваются методом CreateSection, где вторым аргументом указывается колонка ("Left" или "Right"):  

Lualocal WeaponsLeft = Weapons:CreateSection("Weapons", "Left")

Переключатели (Toggle):
Добавляются через метод AddToggle с параметрами имени, дефолтного состояния и колбэка:  

LuaWeaponsLeft:AddToggle({ 
    Name = "Enable", 
    Default = true, 
    Callback = function(state) 
        -- код при переключении 
    end 
})

Ползунки (Slider):
Настраиваются методом AddSlider с указанием минимума, максимума, дефолтного значения и суффикса единиц измерения:  

LuaWeaponsLeft:AddSlider({ 
    Name = "Spread", 
    Min = 0, 
    Max = 100, 
    Default = 39, 
    Suffix = "%", 
    Callback = function(value) 
        -- код при изменении значения 
    end 
})

Бинды клавиш (Keybind):
Задаются методом AddKeybind с указанием клавиши по умолчанию и функции обработки нажатия:  

LuaAurasRight:AddKeybind({ 
    Name = "Keybind", 
    Default = Enum.KeyCode.E, 
    Callback = function(key) 
        print("Bound to:", key) 
    end 
})
