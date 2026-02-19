function plot_matrix(mat)

[n_rows, n_cols]=size(mat);

imagesc(mat);           %# Create a colored plot of the matrix values
colormap(flipud(gray));  %# Change the colormap to gray (so higher values are
                         %#   black and lower values are white)

textStrings = num2str(mat(:),'%0.0f'); %'%0.2f');  %# Create strings from the matrix values
textStrings = strtrim(cellstr(textStrings));  %# Remove any space padding

[x,y] = meshgrid(1:n_cols,1:n_rows);   %# Create x and y coordinates for the strings
hStrings = text(x(:),y(:),textStrings(:),...      %# Plot the strings
                'HorizontalAlignment','center','FontSize',22);
midValue = mean(get(gca,'CLim'));  %# Get the middle value of the color range
textColors = repmat(mat(:) > midValue,1,3);  %# Choose white or black for the
                                             %#   text color of the strings so
                                             %#   they can be easily seen over
                                             %#   the background color
set(hStrings,{'Color'},num2cell(textColors,2));  %# Change the text colors

 screen_size = get(0, 'ScreenSize');
                set(gcf, 'Position', [0 0 screen_size(3) screen_size(4) ] );

set(gca,'FontSize', 16, 'XTick',1:14,...                         %# Change the axes tick marks
        'XTickLabel',{'A','B','C','D','E','F','G','H','I','L','M','N','O','P'},...  %#   and tick labels
        'YTick',1:8,...
        'YTickLabel',{'a','b','c','d','e','f','g','h'},...
        'TickLength',[0 0]);