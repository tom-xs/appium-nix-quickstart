import time
from appium import webdriver
from appium.options.android import UiAutomator2Options

options = UiAutomator2Options()
options.platform_name = "Android"
options.automation_name = "UIAutomator2"
options.app_package = "com.android.settings"
options.app_activity = ".Settings"
options.no_reset = True

appium_server_url = "http://localhost:4723"

print("Connecting to Appium Server...")
driver = webdriver.Remote(appium_server_url, options=options)

try:
    print("Successfully connected! Opened Android Settings.")
    time.sleep(2)

    print("Performing a scroll action...")
    window_size = driver.get_window_size()
    start_x = window_size["width"] // 2
    start_y = int(window_size["height"] * 0.8)
    end_y = int(window_size["height"] * 0.2)

    driver.swipe(start_x, start_y, start_x, end_y, 400)
    print("Scroll complete.")
    driver.save_screenshot("post_scroll_proof.png")
    time.sleep(3)

finally:
    print("Closing session.")
    driver.quit()
