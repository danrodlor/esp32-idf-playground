#include "esp_log.h"
#include "freertos/FreeRTOS.h"
#include "led_strip.h"

static const char *TAG = "app";

static const uint32_t sleep_time_ms = 1000;
static led_strip_handle_t led = NULL;

void app_main(void) {
    led_strip_config_t led_config = {
        .strip_gpio_num = GPIO_NUM_18,
        .max_leds = 1,
        .led_model = LED_MODEL_WS2812,
        .color_component_format = LED_STRIP_COLOR_COMPONENT_FMT_GRB,
        .flags =
            {
                .invert_out = false,
            },
    };

    led_strip_rmt_config_t rmt_config = {
        .clk_src = RMT_CLK_SRC_DEFAULT,
        .resolution_hz = 10 * 1000 * 1000,
        .mem_block_symbols = 64,
        .flags =
            {
                .with_dma = false,
            },
    };

    bool led_state = false;

    ESP_ERROR_CHECK(led_strip_new_rmt_device(&led_config, &rmt_config, &led));

    while (true) {
        if (led_state) {
            led_strip_set_pixel(led, 0, 5, 1, 5);
            led_strip_refresh(led);
        } else {
            led_strip_clear(led);
        }

        ESP_LOGI(TAG, "LED is %s", led_state ? "ON" : "OFF");

        led_state = !led_state;

        vTaskDelay(pdMS_TO_TICKS(sleep_time_ms));
    }
}
