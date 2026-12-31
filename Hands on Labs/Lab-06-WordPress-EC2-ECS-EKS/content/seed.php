<?php
// Creates or updates the home page and the article. Run inside a WordPress container by deploy.sh.
require '/var/www/html/wp-load.php';
kses_remove_filters();   // trusted content from this repository
[, $ec2, $ecs, $eks, $dir] = $argv;

function upsert(string $type, string $slug, string $title, string $html): int {
    $old = get_posts(['post_type' => $type, 'name' => $slug, 'post_status' => 'any', 'numberposts' => 1]);
    $id = wp_insert_post(wp_slash(['ID' => $old[0]->ID ?? 0, 'post_type' => $type, 'post_name' => $slug, 'post_title' => $title,
        'post_content' => "<!-- wp:html -->\n$html\n<!-- /wp:html -->", 'post_status' => 'publish', 'post_author' => 1]), true);
    if (is_wp_error($id)) { fwrite(STDERR, $id->get_error_message() . "\n"); exit(1); }
    return $id;
}

$article = upsert('post', 'wordpress-three-ways', 'One WordPress, three platforms: EC2, ECS and EKS with CloudFormation', file_get_contents("$dir/article.html"));
$row = fn($name, $url, $own, $compute, $heal) => "<tr><td><a href=\"" . esc_url($url) . "\">$name</a></td><td>$own</td><td>$compute</td><td>$heal</td></tr>";
$home = upsert('page', 'home', 'One WordPress, three platforms',
    '<p>You are on [served_by]. Open the other two: the words stay the same, because all three share one Amazon RDS database.</p>'
    . '<div style="overflow-x:auto"><table><thead><tr><th>Open it</th><th>You manage</th><th>Runs on</th><th>If a copy dies</th></tr></thead><tbody>'
    . $row('Amazon EC2', $ec2, 'The server, OS and Docker', '1 instance', 'The site is down until Docker or you restart it')
    . $row('Amazon ECS', $ecs, 'The task definition', '2 Fargate tasks', 'ECS starts a new task')
    . $row('Amazon EKS', $eks, 'Kubernetes objects', '2 Pods on Auto Mode nodes', 'Kubernetes starts a new Pod')
    . '</tbody></table></div>'
    . '<h2>How it is built</h2><p><a href="/?p=' . $article . '">Read the deep dive, with the real code</a></p>'
    . '<h2>Latest from the AWS News Blog</h2>[aws_news]');
update_option('show_on_front', 'page');
update_option('page_on_front', $home);
foreach (['comment', 'ping'] as $k) { update_option("default_{$k}_status", 'closed'); }   // public site, nobody moderates it
wp_update_post(['ID' => $article, 'comment_status' => 'closed', 'ping_status' => 'closed']);
wp_delete_post(2, true);   // "Sample Page"
wp_delete_post(1, true);   // the "Hello world!" sample that ships with a new install
echo "home=$home article=$article\n";
