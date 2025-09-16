import os
import matplotlib.pyplot as plt
import pandas as pd
import seaborn as sns
import functions as fc


def replace_view(conn, view_name, view_definition):
    """
    Replace an existing SQLite view or create a new one.

    This function attempts to drop an existing view with the given name.
    If it exists, it is dropped; otherwise, no action is taken.
    Then, a new view with the specified name and definition is created.

    Args:
        conn (sqlite3.Connection): SQLite database connection object.
        view_name (str): Name of the view to replace/create.
        view_definition (str): SQL statement defining the view
            (e.g., "CREATE VIEW ... AS SELECT ...").
    """
    with conn:
        cursor = conn.cursor()
        cursor.execute(f'DROP VIEW IF EXISTS {view_name}')
        cursor.execute(view_definition)
        print(f"View '{view_name}' replaced successfully.")


def save_dataframes_by_prefix(globals_dict, prefix, save_directory='pickles'):
    """
    Save DataFrames with a specified prefix to pickle files in a directory.

    Iterates through items in globals_dict and saves any pandas DataFrame
    whose variable name starts with the given prefix.

    Args:
        globals_dict (dict): Dictionary of global variables (e.g., globals()).
        prefix (str): Prefix filter for DataFrame variable names.
        save_directory (str, optional): Directory to save pickle files.
            Defaults to 'pickles'.
    """
    os.makedirs(save_directory, exist_ok=True)
    for name, obj in globals_dict.items():
        if name.startswith(prefix) and isinstance(obj, pd.DataFrame):
            filepath = os.path.join(save_directory, f"{name}.pkl")
            obj.to_pickle(filepath)
            print(f"Saved DataFrame '{name}' to {filepath}")


sns.set_theme(style="whitegrid")


def plot_simple_box(data, column, ax):
    """
    Draw a simple horizontal boxplot of a specified column on the given axis.

    Args:
        data (pd.DataFrame): DataFrame containing the data.
        column (str): Column name to plot.
        ax (matplotlib.axes.Axes): Matplotlib axis to plot on.
    """
    ax.grid(False)
    series = data[column].dropna()
    ax.boxplot(
        series,
        vert=False,
        patch_artist=True,
        boxprops=dict(facecolor='#8da0cb', edgecolor='black'),
        medianprops=dict(color='#fc8d62')
    )
    ax.set_title(f"{column}", fontsize=12)
    ax.set_xlabel(column, fontsize=10)
    ax.set_yticks([])


def plot_values(data, x_col, y_col, title, xlabel, ylabel, ax, rotation=0, labelsize=12):
    """
    Draw a navy-blue barplot of y_col vs. x_col with custom styling.

    Args:
        data (pd.DataFrame): DataFrame containing the data.
        x_col (str): Column name for x-axis.
        y_col (str): Column name for y-axis.
        title (str): Plot title.
        xlabel (str): Label for x-axis.
        ylabel (str): Label for y-axis.
        ax (matplotlib.axes.Axes): Matplotlib axis to plot on.
        rotation (int, optional): Rotation angle for x-axis labels. Default is 0.
        labelsize (int, optional): Font size for x-axis labels. Default is 12.
    """
    ax.grid(False)
    sns.barplot(x=x_col, y=y_col, data=data, ax=ax, color='#8da0cb')
    ax.set_title(title, fontsize=14, fontweight='bold')
    ax.set_xlabel(xlabel, fontsize=12)
    ax.set_ylabel(ylabel, fontsize=12)
    ax.tick_params(axis='x', rotation=rotation, labelsize=labelsize)
    ax.xaxis.grid(True, color='white')


def plot_stacked_bar_chart(df, variable1, variable2, series, title=None,
                           xlabel=None, ylabel=None, legend_title=None, ax=None,
                           labelsize=12):
    """
    Create a horizontally stacked bar chart in muted pastel tones.

    Args:
        df (pd.DataFrame): DataFrame containing the data.
        variable1 (str): First categorical variable for grouping.
        variable2 (str): Second categorical variable for grouping.
        series (str): Column name for values to aggregate and plot.
        title (str, optional): Chart title.
        xlabel (str, optional): Label for x-axis.
        ylabel (str, optional): Label for y-axis.
        legend_title (str, optional): Title for the legend.
        ax (matplotlib.axes.Axes, optional): Axis to plot on.
        labelsize (int, optional): Font size for x-axis labels.
    """
    palette = sns.color_palette("pastel", n_colors=df[variable2].nunique())

    grouped = df.groupby([variable1, variable2])[series].sum().reset_index()
    pivot = grouped.pivot(index=variable2, columns=variable1, values=series)
    ax.grid(False)

    pivot.plot(kind='barh', stacked=True, ax=ax, color=palette, edgecolor='white')
    ax.set_title(title or "", fontsize=14, fontweight='bold')
    ax.set_xlabel(xlabel or "", fontsize=12)
    ax.set_ylabel(ylabel or "", fontsize=12)
    ax.legend(title=legend_title, fontsize=10, title_fontsize=11, loc='lower right')
    ax.tick_params(axis='x', labelsize=labelsize)
    plt.tight_layout()


def annotate_bars(ax, fmt="{:d}", xytext=(0, 3), fontsize=10, color="black"):
    """
    Annotate each bar in a bar plot with its height.

    Args:
        ax (matplotlib.axes.Axes): The axis object containing the bars.
        fmt (str, optional): Format string for annotation text.
            Defaults to '{:.1f}'.
        xytext (tuple, optional): Offset (x, y) in points from bar top.
            Defaults to (0, 3).
        fontsize (int, optional): Font size of annotation text.
            Defaults to 10.
        color (str, optional): Text color. Defaults to 'black'.
    """
    for bar in ax.patches:
        height = int(round(bar.get_height()))
        ax.annotate(
            fmt.format(height),
            xy=(bar.get_x() + bar.get_width() / 2, height),
            xytext=xytext,
            textcoords="offset points",
            ha="center",
            va="bottom",
            fontsize=fontsize,
            color=color,
        )


def plot_line_by_group(df, x_col, y_col, group_col,
                       title=None, xlabel=None, ylabel=None,
                       ax=None, marker='o', linewidth=2, palette=None):
    """
    Plot separate lines for each category in group_col.

    Args:
        df (pd.DataFrame): DataFrame containing data.
        x_col (str): Column name for x-axis.
        y_col (str): Column name for y-axis.
        group_col (str): Column name for grouping lines.
        title (str, optional): Plot title.
        xlabel (str, optional): Label for x-axis.
        ylabel (str, optional): Label for y-axis.
        ax (matplotlib.axes.Axes, optional): Axis to plot on.
        marker (str, optional): Marker style. Defaults to 'o'.
        linewidth (int, optional): Line width. Defaults to 2.
        palette (list, optional): Color palette. Defaults to None.

    Returns:
        matplotlib.axes.Axes: Axis with the plot.
    """
    if ax is None:
        fig, ax = plt.subplots(figsize=(8, 5))
    if palette is None:
        palette = sns.color_palette(n_colors=df[group_col].nunique())
    ax.grid(False)
    sns.lineplot(
        data=df,
        x=x_col,
        y=y_col,
        hue=group_col,
        marker=marker,
        linewidth=linewidth,
        palette=palette,
        ax=ax
    )
    ax.set_title(title or "", fontsize=14, fontweight='bold')
    ax.set_xlabel(xlabel or "", fontsize=12)
    ax.set_ylabel(ylabel or "", fontsize=12)
    ax.legend(title=group_col, fontsize=10, title_fontsize=11)
    ax.grid(True, linestyle="--", alpha=0.5)

    return ax
