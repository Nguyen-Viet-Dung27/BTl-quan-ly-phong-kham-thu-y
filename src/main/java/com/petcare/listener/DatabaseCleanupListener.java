package com.petcare.listener;

import com.mysql.cj.jdbc.AbandonedConnectionCleanupThread;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;
import java.sql.Driver;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Enumeration;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebListener
public class DatabaseCleanupListener implements ServletContextListener {

    private static final Logger LOGGER = Logger.getLogger(DatabaseCleanupListener.class.getName());

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        // Initialization if needed
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        // Unregister JDBC drivers
        Enumeration<Driver> drivers = DriverManager.getDrivers();
        while (drivers.hasMoreElements()) {
            Driver driver = drivers.nextElement();
            try {
                DriverManager.deregisterDriver(driver);
                LOGGER.info("Deregistered JDBC driver: " + driver);
            } catch (SQLException e) {
                LOGGER.log(Level.SEVERE, "Error deregistering JDBC driver: " + driver, e);
            }
        }

        // Stop MySQL abandoned connection cleanup thread
        try {
            AbandonedConnectionCleanupThread.checkedShutdown();
            LOGGER.info("MySQL AbandonedConnectionCleanupThread stopped successfully.");
        } catch (Exception e) {
            LOGGER.log(Level.SEVERE, "Error stopping MySQL AbandonedConnectionCleanupThread", e);
        }
    }
}
