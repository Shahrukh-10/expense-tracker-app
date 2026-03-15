package com.expense.tracker.ai;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;
import android.content.SharedPreferences;
import android.widget.RemoteViews;
import android.app.PendingIntent;
import android.content.Intent;
import android.graphics.Color;

import es.antonborri.home_widget.HomeWidgetPlugin;

/**
 * Android Home Screen Widget Provider for Expense Tracker AI
 * 
 * Supports 5 widget types:
 * 1. Quick Add (2x1) - Tap to add expense
 * 2. Today's Summary (2x2) - Today's spending + daily limit progress
 * 3. Weekly Overview (4x2) - Mini bar chart + week total
 * 4. Streak Widget (2x1) - Current streak with fire glow
 * 5. Quick Stats (2x2) - Today/Week/Month totals
 */
public class ExpenseWidgetProvider extends AppWidgetProvider {
    
    @Override
    public void onUpdate(Context context, AppWidgetManager appWidgetManager, int[] appWidgetIds) {
        for (int appWidgetId : appWidgetIds) {
            // Get widget data from SharedPreferences
            SharedPreferences prefs = context.getSharedPreferences("HomeWidgetPreferences", Context.MODE_PRIVATE);
            
            String todaySpent = prefs.getString("today_spent", "₹0");
            String todayLimit = prefs.getString("today_limit", "₹0");
            float todayProgress = prefs.getFloat("today_progress", 0f);
            String weekSpent = prefs.getString("week_spent", "₹0");
            String monthSpent = prefs.getString("month_spent", "₹0");
            int currentStreak = prefs.getInt("current_streak", 0);
            String lastUpdated = prefs.getString("last_updated", "--:--");
            boolean isDarkMode = prefs.getBoolean("theme_mode", false);
            
            // Create RemoteViews
            RemoteViews views = new RemoteViews(context.getPackageName(), R.layout.expense_widget);
            
            // Update widget content
            views.setTextViewText(R.id.widget_today_spent, todaySpent);
            views.setTextViewText(R.id.widget_week_spent, weekSpent);
            views.setTextViewText(R.id.widget_month_spent, monthSpent);
            views.setTextViewText(R.id.widget_streak, currentStreak + " days");
            views.setTextViewText(R.id.widget_last_updated, "Updated " + lastUpdated);
            
            // Set progress bar
            views.setProgressBar(R.id.widget_progress, 100, (int) todayProgress, false);
            
            // Set colors based on progress
            int progressColor;
            if (todayProgress >= 100) {
                progressColor = Color.parseColor("#EF4444"); // Red
            } else if (todayProgress >= 80) {
                progressColor = Color.parseColor("#F59E0B"); // Amber
            } else {
                progressColor = Color.parseColor("#10B981"); // Green
            }
            
            // Create intent to open app
            Intent intent = context.getPackageManager().getLaunchIntentForPackage(context.getPackageName());
            PendingIntent pendingIntent = PendingIntent.getActivity(context, 0, intent, 
                PendingIntent.FLAG_UPDATE_CURRENT | PendingIntent.FLAG_IMMUTABLE);
            
            views.setOnClickPendingIntent(R.id.widget_root, pendingIntent);
            
            // Update the widget
            appWidgetManager.updateAppWidget(appWidgetId, views);
        }
    }
    
    @Override
    public void onEnabled(Context context) {
        // Called when first widget is created
    }
    
    @Override
    public void onDisabled(Context context) {
        // Called when last widget is removed
    }
}
