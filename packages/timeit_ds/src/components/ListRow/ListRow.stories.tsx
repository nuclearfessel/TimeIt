import type { Meta, StoryObj } from '@storybook/react-vite';
import { ListRow } from './ListRow';

const meta = {
  title: 'Components/ListRow',
  component: ListRow,
  tags: ['autodocs'],
} satisfies Meta<typeof ListRow>;

export default meta;
type Story = StoryObj<typeof meta>;

export const Default: Story = {};
