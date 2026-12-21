$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationFramework
$c = $env:CLICKIQ_UI_CATALOG | ConvertFrom-Json
$p = $env:CLICKIQ_UI_CURRENT | ConvertFrom-Json
$window = New-Object Windows.Window
$window.Title = 'ClickIQ - Personalization'
$window.SizeToContent = 'WidthAndHeight'
$window.WindowStartupLocation = 'CenterScreen'
$root = New-Object Windows.Controls.StackPanel
$root.Margin = '20'
$root.Width = 380
$window.Content = $root
$tabs = New-Object Windows.Controls.TabControl
[void]$root.Children.Add($tabs)
$controls = @{}
function Add-Page($title) {
    $tab = New-Object Windows.Controls.TabItem
    $tab.Header = $title
    $tab.Content = New-Object Windows.Controls.StackPanel
    $tab.Content.Margin = '16'
    [void]$tabs.Items.Add($tab)
    return $tab.Content
}
function Add-Field($panel, $name, $control) {
    $label = New-Object Windows.Controls.Label
    $label.Content = $name
    $label.Target = $control
    [Windows.Automation.AutomationProperties]::SetName($control,$name)
    $control.Padding = '6'
    [void]$panel.Children.Add($label)
    [void]$panel.Children.Add($control)
}
function Add-Choice($panel, $key, $options) {
    $combo = New-Object Windows.Controls.ComboBox
    foreach ($item in $options.PSObject.Properties) {
        $row = New-Object Windows.Controls.ComboBoxItem
        $row.Content = @($item.Value)[0]
        $row.Tag = $item.Name
        [void]$combo.Items.Add($row)
        if ($item.Name -eq $p.$key) { $combo.SelectedItem = $row }
    }
    $controls[$key] = $combo
    Add-Field $panel $key $combo
}
$pointer = Add-Page 'Customize Pointer'
Add-Choice $pointer Finish $c.finishes
Add-Choice $pointer Palette $c.palettes
$size = New-Object Windows.Controls.ComboBox
$size.ItemsSource = ($c.sizeRange[0]..$c.sizeRange[1])
$size.SelectedIndex = $p.size - $c.sizeRange[0]
Add-Field $pointer Size $size
$rgb = New-Object Windows.Controls.TextBox
$rgb.Text = $p.customRGB
$rgb.MaxLength = 6
Add-Field $pointer 'Custom RGB' $rgb
$rgb.Add_TextChanged({ $controls.Palette.SelectedItem = $controls.Palette.Items | Where-Object Tag -eq 'custom' })
$theme = Add-Page 'Customize Theme'
Add-Choice $theme Theme $c.themes
Add-Choice $theme Font $c.fonts
$preview = New-Object Windows.Controls.Label
$preview.Padding = '16'
$preview.Margin = '0,14'
$preview.FontSize = 18
[void]$root.Children.Add($preview)
function Update-Preview {
    $id = $controls.Theme.SelectedItem.Tag
    $colors = $c.themes.$id
    $preview.Content = 'ClickIQ - ' + $colors[0]
    $preview.Background = '#' + $colors[5]
    $preview.Foreground = '#' + $colors[1]
    $font = $controls.Font.SelectedItem.Content
    $preview.FontFamily = if ($font -eq 'System') { $window.FontFamily } else { "$font, Segoe UI" }
}
$controls.Theme.Add_SelectionChanged({ Update-Preview })
$controls.Font.Add_SelectionChanged({ Update-Preview })
Update-Preview
$apply = New-Object Windows.Controls.Button
$apply.Content = 'Apply'
$apply.Padding = '12,6'
$apply.IsDefault = $true
$apply.Add_Click({
    if ($rgb.Text -notmatch '^[0-9a-f]{6}$') {
        [void][Windows.MessageBox]::Show('Enter six hex digits, for example 202124.')
        return
    }
    foreach ($key in $controls.Keys) { $p.$key = $controls[$key].SelectedItem.Tag }
    $p.size = $size.SelectedItem
    $p.customRGB = $rgb.Text.ToUpperInvariant()
    $window.DialogResult = $true
})
[void]$root.Children.Add($apply)
if ($window.ShowDialog()) { $p | ConvertTo-Json -Compress }
