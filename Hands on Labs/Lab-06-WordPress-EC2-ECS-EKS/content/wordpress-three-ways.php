<?php
/* Plugin Name: WordPress three ways - [aws_news] and [served_by] shortcodes */

// Latest five AWS News Blog posts. WordPress core parses the feed and caches it in the database.
add_shortcode('aws_news', function () {
    require_once ABSPATH . WPINC . '/feed.php';
    $ttl = fn() => HOUR_IN_SECONDS;
    add_filter('wp_feed_cache_transient_lifetime', $ttl);
    $feed = fetch_feed('https://aws.amazon.com/blogs/aws/feed/');
    remove_filter('wp_feed_cache_transient_lifetime', $ttl);
    if (is_wp_error($feed)) {
        return '<p>The AWS News Blog feed is not reachable right now.</p>';
    }
    $items = '';
    foreach ($feed->get_items(0, 5) as $item) {
        $items .= sprintf('<li><a href="%s">%s</a><br><small>%s</small></li>',
            esc_url($item->get_permalink()), esc_html($item->get_title()), esc_html($item->get_date('j M Y')));
    }
    return "<ul>$items</ul>";
});

add_shortcode('served_by', fn() => sprintf('<strong>%s</strong> (container <code>%s</code>)',
    esc_html(getenv('PLATFORM') ?: 'unknown'), esc_html(gethostname())));
