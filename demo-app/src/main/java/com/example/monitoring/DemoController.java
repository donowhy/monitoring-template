package com.example.monitoring;

import io.micrometer.core.instrument.Counter;
import io.micrometer.core.instrument.MeterRegistry;
import java.time.Instant;
import java.util.Map;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
public class DemoController {

    private static final Logger log = LoggerFactory.getLogger(DemoController.class);

    private final Counter helloCounter;

    public DemoController(MeterRegistry registry) {
        this.helloCounter = Counter.builder("demo.hello.requests")
                .description("Number of successful hello requests")
                .register(registry);
    }

    @GetMapping("/hello")
    public Map<String, String> hello() {
        helloCounter.increment();
        log.info("Handled hello request");
        return Map.of("message", "hello from demo-app", "timestamp", Instant.now().toString());
    }

    @GetMapping("/fail")
    @ResponseStatus(HttpStatus.INTERNAL_SERVER_ERROR)
    public Map<String, String> fail() {
        log.error("Generated an intentional test error");
        return Map.of("message", "intentional test error");
    }
}

