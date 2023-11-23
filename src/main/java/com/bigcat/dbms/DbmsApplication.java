package com.bigcat.dbms;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.annotation.ComponentScan;
import org.springframework.context.event.EventListener;
import org.springframework.stereotype.Component;

@SpringBootApplication
public class DbmsApplication {
    protected Logger logger = LoggerFactory.getLogger(DbmsApplication.class);

    public static void main(String[] args) {
        SpringApplication.run(DbmsApplication.class, args);
    }

    @Value(("${server.port}"))
    private String serverPort;

    @EventListener({ApplicationReadyEvent.class})
    private void onReadyEvent() {
        logger.info("系统已启动，在[{}://localhost:{}]", "http", serverPort);
    }
}
